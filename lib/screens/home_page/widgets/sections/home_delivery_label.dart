import '../../../../model/user_location/user_location_model.dart';
import '../../../../services/location/address_label.dart';
import '../../../address_list_page/model/get_address_list_model.dart';

/// What the home header says about the delivery location (customer redesign, Dec 2026).
///
/// "Deliver to HOME ▾" when the stored location is one of the customer's saved addresses (same
/// coordinates), with that address on the line under it; otherwise "Deliver to <area> ▾".
///
/// Why: picking a saved address stores its free-text first line as the location's `area`
/// (saved_address_list_widget.dart), and the header used to print `area` as the title. Some customers type
/// a contact number or name into that line, so the header showed a phone number instead of a place. The
/// saved address's TYPE is now the title, and every line goes through [AddressLabel] which drops phone
/// numbers, plus codes and coordinates.
class HomeDeliveryLabel {
  const HomeDeliveryLabel({this.addressType, this.place = '', this.address = ''});

  /// The saved address type ('home', 'work', 'other' or a custom label) when the location is a saved
  /// address; null otherwise.
  final String? addressType;

  /// Area / locality name ("C-Scheme"); never a phone number. Empty when nothing readable is known.
  final String place;

  /// The one line under the title (cleaned address).
  final String address;

  /// False when there is no stored location (or nothing readable in it): the header then asks the
  /// customer to select one.
  bool get hasLocation => addressType != null || place.isNotEmpty;

  /// Coordinates closer than this (~1 m) are the same spot.
  static const double _sameSpot = 0.00001;

  /// The saved address at [loc]'s coordinates, if any.
  static AddressListData? savedAddressAt(UserLocation? loc, Iterable<AddressListData> saved) {
    if (loc == null) return null;
    for (final a in saved) {
      final lat = double.tryParse(a.latitude ?? '');
      final lng = double.tryParse(a.longitude ?? '');
      if (lat == null || lng == null) continue;
      if ((lat - loc.latitude).abs() < _sameSpot && (lng - loc.longitude).abs() < _sameSpot) return a;
    }
    return null;
  }

  /// The header label for [loc] given the customer's [saved] addresses (empty for guests / while loading).
  static HomeDeliveryLabel resolve(UserLocation? loc, Iterable<AddressListData> saved) {
    if (loc == null) return const HomeDeliveryLabel();
    final header = AddressLabel.forHeader(loc);
    final match = savedAddressAt(loc, saved);
    if (match == null) return HomeDeliveryLabel(place: header.title, address: header.subtitle);

    final type = (match.addressType ?? '').trim();
    final line = AddressLabel.cleanAddress([
      match.addressLine1,
      match.addressLine2,
      match.city,
      match.state,
    ].where((p) => p != null && p.trim().isNotEmpty).join(', '));
    return HomeDeliveryLabel(
      addressType: type.isEmpty ? 'other' : type,
      place: header.title,
      address: line.isNotEmpty ? line : header.subtitle,
    );
  }
}
