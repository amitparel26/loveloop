import 'package:flutter_test/flutter_test.dart';
import 'package:love_loop/view_models/phone_auth_provider.dart';

void main() {
  group('phone number', () {
    late PhoneAuthProvider p;
    setUp(() => p = PhoneAuthProvider());

    test('defaults to +91 and builds E.164', () {
      p.phoneController.text = '98765 43210';
      expect(p.fullNumber, '+919876543210');
      expect(p.isPhoneValid, isTrue);
    });

    test('other country codes, with or without +', () {
      p.countryCodeController.text = '44';
      p.phoneController.text = '7700900123';
      expect(p.fullNumber, '+447700900123');
      expect(p.isPhoneValid, isTrue);
    });

    test('too short or empty is not valid', () {
      p.phoneController.text = '123';
      expect(p.isPhoneValid, isFalse);
      p.phoneController.text = '';
      expect(p.isPhoneValid, isFalse);
    });

    test('code is complete at 6 digits', () {
      p.otpController.text = '12345';
      expect(p.isOtpComplete, isFalse);
      p.otpController.text = '123456';
      expect(p.isOtpComplete, isTrue);
    });
  });
}
