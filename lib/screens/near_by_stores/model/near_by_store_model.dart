
import '../../../config/helper.dart';
import '../../../model/store_fulfilment.dart';

class NearbyStoresModel {
  final bool? success;
  final String? message;
  final NearbyStoresPageData? data;

  NearbyStoresModel({
    this.success,
    this.message,
    this.data,
  });

  factory NearbyStoresModel.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return NearbyStoresModel(
      success: parseBool(json['success']),
      message: parseString(json['message']),
      // Outside every delivery zone `GET delivery-zone/stores` answers `data: []` (no paginator): that is
      // "no shop serves this place", an empty first and last page, not a parse error (#196).
      data: raw is Map<String, dynamic>
          ? NearbyStoresPageData.fromJson(raw)
          : raw is List && raw.isEmpty
              ? NearbyStoresPageData(currentPage: 1, lastPage: 1, total: 0)
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    if (data != null) 'data': data!.toJson(),
  };
}

class NearbyStoresPageData {
  final int? currentPage;
  final List<StoreData> stores;
  final String? firstPageUrl;
  final int? from;
  final int? lastPage;
  final String? lastPageUrl;
  final List<PaginationLink> links;
  final String? nextPageUrl;
  final String? path;
  final int? perPage;
  final String? prevPageUrl;
  final int? to;
  final int? total;

  NearbyStoresPageData({
    this.currentPage,
    this.stores = const [],
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.links = const [],
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  factory NearbyStoresPageData.fromJson(Map<String, dynamic> json) {
    return NearbyStoresPageData(
      currentPage: parseInt(json['current_page']),
      stores: _parseStores(json['data']),
      firstPageUrl: parseString(json['first_page_url']),
      from: parseInt(json['from']),
      lastPage: parseInt(json['last_page']),
      lastPageUrl: parseString(json['last_page_url']),
      links: _parseLinks(json['links']),
      nextPageUrl: parseString(json['next_page_url']),
      path: parseString(json['path']),
      perPage: parseInt(json['per_page']),
      prevPageUrl: parseString(json['prev_page_url']),
      to: parseInt(json['to']),
      total: parseInt(json['total']),
    );
  }

  Map<String, dynamic> toJson() => {
    'current_page': currentPage,
    'data': stores.map((e) => e.toJson()).toList(),
    'first_page_url': firstPageUrl,
    'from': from,
    'last_page': lastPage,
    'last_page_url': lastPageUrl,
    'links': links.map((e) => e.toJson()).toList(),
    'next_page_url': nextPageUrl,
    'path': path,
    'per_page': perPage,
    'prev_page_url': prevPageUrl,
    'to': to,
    'total': total,
  };

  static List<StoreData> _parseStores(dynamic value) {
    if (value is! Iterable) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(StoreData.fromJson)
        .toList();
  }

  static List<PaginationLink> _parseLinks(dynamic value) {
    if (value is! Iterable) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(PaginationLink.fromJson)
        .toList();
  }
}

class StoreData {
  final int? id;
  final String? name;
  final String? slug;
  final int? productCount;
  final String? description;
  final String? contactNumber;
  final String? contactEmail;
  final String? address;
  final String? latitude;
  final String? longitude;
  final double? distance;
  final String? timing;
  final String? logo;
  final String? banner;
  final bool? sameLocation;
  final String? createdAt;
  final String? updatedAt;
  final String? verificationStatus;
  final String? visibilityStatus;
  final StoreStatus? status;
  final String? avgProductsRating;
  final String? avgStoreRating;
  final int? totalStoreFeedback;
  final bool? isRecommended;
  // Shop-Follow fields surfaced by the backend (StoreResource + withCount).
  // Both are nullable so older list endpoints that haven't been updated
  // upstream still deserialize cleanly without crashing.
  final bool? isFollowed;
  final int? followersCount;
  /// How the shop hands over orders (#94); a missing flag (older server) means
  /// it delivers.
  final bool allowSelfPickup;
  final bool allowHomeDelivery;
  /// 'delivery' | 'pickup' | 'both'.
  final String fulfilmentMode;

  StoreData({
    this.id,
    this.name,
    this.slug,
    this.productCount,
    this.description,
    this.contactNumber,
    this.contactEmail,
    this.address,
    this.latitude,
    this.longitude,
    this.distance,
    this.timing,
    this.logo,
    this.banner,
    this.sameLocation,
    this.createdAt,
    this.updatedAt,
    this.verificationStatus,
    this.visibilityStatus,
    this.status,
    this.avgProductsRating,
    this.avgStoreRating,
    this.totalStoreFeedback,
    this.isRecommended,
    this.isFollowed,
    this.followersCount,
    this.allowSelfPickup = false,
    this.allowHomeDelivery = true,
    this.fulfilmentMode = 'delivery',
  });

  /// The shop never delivers: customers collect the order there.
  bool get isPickupOnly => !allowHomeDelivery;

  factory StoreData.fromJson(Map<String, dynamic> json) {
    final fulfilment = StoreFulfilment.fromJson(json);
    return StoreData(
      id: parseInt(json['id']),
      name: parseString(json['name']),
      slug: parseString(json['slug']),
      productCount: parseInt(json['product_count']),
      description: parseString(json['description']),
      contactNumber: parseString(json['contact_number']),
      contactEmail: parseString(json['contact_email']),
      address: parseString(json['address']),
      latitude: parseString(json['latitude']),
      longitude: parseString(json['longitude']),
      distance: parseDouble(json['distance']),
      timing: parseString(json['timing']),
      logo: parseString(json['logo']),
      banner: parseString(json['banner']),
      sameLocation: parseBool(json['same_location']),
      createdAt: parseString(json['created_at']),
      updatedAt: parseString(json['updated_at']),
      verificationStatus: parseString(json['verification_status']),
      visibilityStatus: parseString(json['visibility_status']),
      status: json['status'] != null ? StoreStatus.fromJson(json['status']) : null,
      avgProductsRating: parseString(json['avg_products_rating']),
      avgStoreRating: parseString(json['avg_store_rating']),
      totalStoreFeedback: parseInt(json['total_store_feedback']),
      isRecommended: parseBool(json['is_recommended']),
      isFollowed: parseBool(json['is_followed']),
      followersCount: parseInt(json['followers_count']),
      allowSelfPickup: fulfilment.allowSelfPickup,
      allowHomeDelivery: fulfilment.allowHomeDelivery,
      fulfilmentMode: fulfilment.mode,
    );
  }

  /// Returns a copy with overridden fields. Used by the follow flow so the
  /// UI can optimistically flip [isFollowed] / [followersCount] without
  /// mutating the underlying model instance.
  StoreData copyWith({
    bool? isFollowed,
    int? followersCount,
  }) {
    return StoreData(
      id: id,
      name: name,
      slug: slug,
      productCount: productCount,
      description: description,
      contactNumber: contactNumber,
      contactEmail: contactEmail,
      address: address,
      latitude: latitude,
      longitude: longitude,
      distance: distance,
      timing: timing,
      logo: logo,
      banner: banner,
      sameLocation: sameLocation,
      createdAt: createdAt,
      updatedAt: updatedAt,
      verificationStatus: verificationStatus,
      visibilityStatus: visibilityStatus,
      status: status,
      avgProductsRating: avgProductsRating,
      avgStoreRating: avgStoreRating,
      totalStoreFeedback: totalStoreFeedback,
      isRecommended: isRecommended,
      isFollowed: isFollowed ?? this.isFollowed,
      followersCount: followersCount ?? this.followersCount,
      allowSelfPickup: allowSelfPickup,
      allowHomeDelivery: allowHomeDelivery,
      fulfilmentMode: fulfilmentMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'product_count': productCount,
    'description': description,
    'contact_number': contactNumber,
    'contact_email': contactEmail,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'distance': distance,
    'timing': timing,
    'logo': logo,
    'banner': banner,
    'same_location': sameLocation,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'verification_status': verificationStatus,
    'visibility_status': visibilityStatus,
    if (status != null) 'status': status!.toJson(),
    'avg_products_rating': avgProductsRating,
    'avg_store_rating': avgStoreRating,
    'total_store_feedback': totalStoreFeedback,
    'is_recommended': isRecommended,
    'is_followed': isFollowed,
    'followers_count': followersCount,
    'allow_self_pickup': allowSelfPickup,
    'allow_home_delivery': allowHomeDelivery,
    'fulfilment_mode': fulfilmentMode,
  };
}

class StoreStatus {
  final bool? isOpen;
  final String? status;

  /// Next change by the store's hours (#175 follow-up), "HH:MM" store-local; null when unknown:
  /// [closesAt] while open, [opensAt] + [opensDay] ('today' | 'tomorrow' | mon..sun) while closed.
  final String? opensAt;
  final String? opensDay;
  final String? closesAt;

  StoreStatus({
    this.isOpen,
    this.status,
    this.opensAt,
    this.opensDay,
    this.closesAt,
  });

  factory StoreStatus.fromJson(Map<String, dynamic> json) {
    return StoreStatus(
      isOpen: parseBool(json['is_open']),
      status: parseString(json['status']),
      opensAt: parseString(json['opens_at']),
      opensDay: parseString(json['opens_day']),
      closesAt: parseString(json['closes_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'is_open': isOpen,
    'status': status,
    'opens_at': opensAt,
    'opens_day': opensDay,
    'closes_at': closesAt,
  };
}

class PaginationLink {
  final String? url;
  final String? label;
  final bool? active;

  PaginationLink({
    this.url,
    this.label,
    this.active,
  });

  factory PaginationLink.fromJson(Map<String, dynamic> json) {
    return PaginationLink(
      url: parseString(json['url']),
      label: parseString(json['label']),
      active: parseBool(json['active']),
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'label': label,
    'active': active,
  };
}