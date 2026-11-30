import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/services/location/address_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';

UserLocation loc({
  String full = '',
  String area = '',
  String city = '',
  String state = '',
}) =>
    UserLocation(
      latitude: 27.17,
      longitude: 75.72,
      fullAddress: full,
      area: area,
      city: city,
      state: state,
      country: 'India',
      pincode: '',
      landmark: '',
      id: 'x',
    );

void main() {
  group('isJunkToken', () {
    test('plus codes, numbers and placeholders are junk', () {
      for (final t in [
        '5Q8G+X3',
        '7JVW5Q8G+X3',
        'W6F7+2Q',
        '27.1702',
        ' 75.7219 ',
        'Sample Address',
        '',
        '  ',
      ]) {
        expect(AddressLabel.isJunkToken(t), isTrue, reason: t);
      }
    });

    test('real names are kept', () {
      for (final t in ['Chomu', 'Station Road', 'Sector 12', 'C+ Mart Road']) {
        expect(AddressLabel.isJunkToken(t), isFalse, reason: t);
      }
    });
  });

  test('cleanAddress drops plus codes, coordinates and duplicates', () {
    expect(
      AddressLabel.cleanAddress(
          '5Q8G+X3, Chomu, Chomu, Rajasthan, 27.1702, 75.7219'),
      'Chomu, Rajasthan',
    );
    expect(AddressLabel.cleanAddress('5Q8G+X3 Chomu, Rajasthan'),
        'Chomu, Rajasthan');
    expect(AddressLabel.cleanAddress('Sample Address, 27.1702, 75.7219'), '');
  });

  group('forHeader', () {
    test('area is the title, rest of address the subtitle', () {
      final l = AddressLabel.forHeader(loc(
        full: 'Station Road, Gandhi Nagar, Chomu, Rajasthan',
        area: 'Gandhi Nagar',
        city: 'Chomu',
      ));
      expect(l.title, 'Gandhi Nagar');
      expect(l.subtitle, 'Station Road, Chomu, Rajasthan');
    });

    test('plus-code-only area falls back to first readable part', () {
      final l = AddressLabel.forHeader(
          loc(full: '5Q8G+X3, Chomu, Rajasthan', area: '5Q8G+X3'));
      expect(l.title, 'Chomu');
      expect(l.subtitle, 'Rajasthan');
    });

    test('coordinate-only address falls back to city/state', () {
      final l = AddressLabel.forHeader(loc(
          full: 'Sample Address, 27.1702, 75.7219',
          city: 'Jaipur',
          state: 'Rajasthan'));
      expect(l.title, 'Jaipur');
      expect(l.subtitle, 'Rajasthan');
    });

    test('nothing readable -> needsName', () {
      final bad = loc(full: '27.1702, 75.7219');
      expect(AddressLabel.forHeader(bad).title, '');
      expect(AddressLabel.needsName(bad), isTrue);
      expect(AddressLabel.needsName(loc(area: 'Chomu')), isFalse);
      expect(AddressLabel.needsName(null), isFalse);
    });
  });

  group('placemarks', () {
    test('best() prefers the placemark that has an area name', () {
      const plusOnly = Placemark(name: '5Q8G+X3', street: '5Q8G+X3');
      const named = Placemark(
        street: 'Station Road',
        subLocality: 'Gandhi Nagar',
        locality: 'Chomu',
        administrativeArea: 'Rajasthan',
      );
      expect(AddressLabel.best([plusOnly, named]), named);
      expect(AddressLabel.best([]).locality, isNull);
    });

    test('areaOf / fullAddressOf skip plus codes', () {
      const p = Placemark(
        name: '5Q8G+X3',
        street: '5Q8G+X3',
        locality: 'Chomu',
        administrativeArea: 'Rajasthan',
      );
      expect(AddressLabel.areaOf(p), 'Chomu');
      expect(AddressLabel.fullAddressOf(p), 'Chomu, Rajasthan');
    });
  });
}
