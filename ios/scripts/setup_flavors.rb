#!/usr/bin/env ruby
# Sets up the iOS side of the Flutter flavors (dev, staging, prod).
# Safe to run again; edit FLAVORS and rerun to add one.
#
#   cd ios && ruby scripts/setup_flavors.rb && pod install
#
# For each flavor it creates:
#   * build configurations Debug-<f>, Release-<f>, Profile-<f> (what
#     `flutter run --flavor <f>` looks for) with the flavor's bundle id,
#     display name and FLAVOR setting
#   * Flutter/<Config>-<f>.xcconfig including the matching Pods xcconfig
#   * a shared scheme named <f>
# and once:
#   * a build phase that copies config/<flavor>/GoogleService-Info.plist
#   * the Podfile configuration map
require 'xcodeproj'
require 'fileutils'

BASE_BUNDLE_ID = 'com.loveloop.app'
FLAVORS = {
  'dev'     => { suffix: '.dev',     name: 'Love Loop Dev' },
  'staging' => { suffix: '.staging', name: 'Love Loop Staging' },
  'prod'    => { suffix: '',         name: 'Love Loop' },
}
BASE_CONFIGS = { 'Debug' => :debug, 'Release' => :release, 'Profile' => :release }
DEFAULT_FLAVOR = 'prod' # what the plain Debug/Release/Profile configs build

IOS_DIR = File.expand_path('..', __dir__)
project = Xcodeproj::Project.open(File.join(IOS_DIR, 'Runner.xcodeproj'))
runner = project.targets.find { |t| t.name == 'Runner' }
tests = project.targets.find { |t| t.name == 'RunnerTests' }
flutter_group = project.main_group['Flutter']

def flavor_settings(settings, flavor, info)
  settings['PRODUCT_BUNDLE_IDENTIFIER'] = BASE_BUNDLE_ID + info[:suffix]
  settings['APP_DISPLAY_NAME'] = info[:name]
  settings['FLAVOR'] = flavor
end

def copy_config(list, base_name, new_name)
  base = list.build_configurations.find { |c| c.name == base_name }
  config = list.build_configurations.find { |c| c.name == new_name }
  unless config
    config = list.project.new(Xcodeproj::Project::Object::XCBuildConfiguration)
    config.name = new_name
    list.build_configurations << config
  end
  config.build_settings = Marshal.load(Marshal.dump(base.build_settings))
  config.base_configuration_reference = base.base_configuration_reference
  config
end

FLAVORS.each do |flavor, info|
  BASE_CONFIGS.each do |base_name, _type|
    name = "#{base_name}-#{flavor}"

    # Flutter/<name>.xcconfig → Pods config of the same name + Generated
    xcconfig_path = File.join(IOS_DIR, 'Flutter', "#{name}.xcconfig")
    File.write(xcconfig_path, <<~XC)
      #include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.#{name.downcase}.xcconfig"
      #include "Generated.xcconfig"
    XC
    # The Flutter group has no folder of its own, so the path includes it
    # (same as Debug.xcconfig). Also drops refs from older runs of this script.
    flutter_group.files.select { |f| f.path == "#{name}.xcconfig" }.each(&:remove_from_project)
    xcconfig_ref = flutter_group.files.find { |f| f.path == "Flutter/#{name}.xcconfig" }
    unless xcconfig_ref
      xcconfig_ref = project.new(Xcodeproj::Project::Object::PBXFileReference)
      xcconfig_ref.name = "#{name}.xcconfig"
      xcconfig_ref.path = "Flutter/#{name}.xcconfig"
      xcconfig_ref.source_tree = '<group>'
      xcconfig_ref.last_known_file_type = 'text.xcconfig'
      flutter_group.children << xcconfig_ref
    end

    copy_config(project.build_configuration_list, base_name, name)

    runner_config = copy_config(runner.build_configuration_list, base_name, name)
    runner_config.base_configuration_reference = xcconfig_ref
    flavor_settings(runner_config.build_settings, flavor, info)

    tests_config = copy_config(tests.build_configuration_list, base_name, name)
    tests_config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] =
      "#{BASE_BUNDLE_ID}#{info[:suffix]}.RunnerTests"
    # CocoaPods sets the Pods-RunnerTests reference on the next pod install
    tests_config.base_configuration_reference = nil
  end
end

# the plain configurations (no --flavor) build the default flavor
runner.build_configurations.each do |c|
  next unless BASE_CONFIGS.key?(c.name)
  flavor_settings(c.build_settings, DEFAULT_FLAVOR, FLAVORS[DEFAULT_FLAVOR])
end
tests.build_configurations.each do |c|
  next unless BASE_CONFIGS.key?(c.name)
  c.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = "#{BASE_BUNDLE_ID}.RunnerTests"
end

# Firebase: copy the flavor's GoogleService-Info.plist into the app, if any
phase_name = 'Copy Firebase config for flavor'
phase = runner.shell_script_build_phases.find { |p| p.name == phase_name } ||
        runner.new_shell_script_build_phase(phase_name)
phase.shell_script = <<~SH
  SRC="${PROJECT_DIR}/config/${FLAVOR}/GoogleService-Info.plist"
  DEST="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
  if [ -f "$SRC" ]; then
    cp "$SRC" "$DEST"
  else
    rm -f "$DEST"
    echo "note: no ${SRC}; push notifications are off for ${FLAVOR}"
  fi
SH
phase.always_out_of_date = '1' if phase.respond_to?(:always_out_of_date=)

project.save

# Shared schemes named after the flavors
schemes_dir = File.join(IOS_DIR, 'Runner.xcodeproj', 'xcshareddata', 'xcschemes')
runner_scheme = File.read(File.join(schemes_dir, 'Runner.xcscheme'))
FLAVORS.each_key do |flavor|
  scheme = runner_scheme.gsub(/buildConfiguration = "(Debug|Release|Profile)"/) do
    %(buildConfiguration = "#{Regexp.last_match(1)}-#{flavor}")
  end
  File.write(File.join(schemes_dir, "#{flavor}.xcscheme"), scheme)
end

# Podfile: tell CocoaPods which configurations are debug / release
podfile_path = File.join(IOS_DIR, 'Podfile')
podfile = File.read(podfile_path)
entries = BASE_CONFIGS.map { |n, t| "  '#{n}' => :#{t}," }
FLAVORS.each_key do |flavor|
  BASE_CONFIGS.each { |n, t| entries << "  '#{n}-#{flavor}' => :#{t}," }
end
podfile.sub!(/project 'Runner', \{.*?\n\}/m, "project 'Runner', {\n#{entries.join("\n")}\n}")
File.write(podfile_path, podfile)

# per-flavor Firebase config folders
FLAVORS.each_key { |f| FileUtils.mkdir_p(File.join(IOS_DIR, 'config', f)) }

puts "Flavors set up: #{FLAVORS.keys.join(', ')}. Now run: pod install"
