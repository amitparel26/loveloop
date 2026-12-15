Put each flavor's Firebase GoogleService-Info.plist in config/<flavor>/.
The "Copy Firebase config for flavor" build phase copies it into the app.
Without one, that flavor builds fine with push notifications off.
