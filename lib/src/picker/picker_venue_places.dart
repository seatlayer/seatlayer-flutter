/// Where a buyer can go in the 3D view, as the page reports it.
library;

import 'package:flutter/foundation.dart';

import '../json.dart';
import '../payloads.dart';
import 'picker_models.dart';

/// The capability under which a page names the levels and areas of its 3D view.
///
/// `picker.setFloor` and `picker.focusSection` go to them, and the filters work
/// in 3D as on the map.
const String seatLayerVenuePlacesCapability = 'venue-3d-places-v1';

/// A zone, or a section of a venue without zones, that a buyer can go to in the
/// 3D view.
@immutable
class SeatLayerPickerVenueArea {
  /// Creates an area.
  const SeatLayerPickerVenueArea({
    required this.id,
    required this.label,
    this.kind = 'zone',
    this.floorId,
    this.note,
  });

  /// What `focusSection` takes to go there, also for a zone.
  final String id;

  /// `zone` or `section`.
  final String kind;

  /// Its name.
  final String label;

  /// The level it is on; null for a zone, which can be on several.
  final String? floorId;

  /// What it starts at, in the page's words: "From €140".
  final String? note;

  /// Decode one area; null for one without an id or a name.
  static SeatLayerPickerVenueArea? fromJson(Object? value) {
    final id = jStr(jGet(value, 'id')) ?? '';
    final label = jStr(jGet(value, 'label')) ?? '';
    if (id.isEmpty || label.isEmpty) return null;
    return SeatLayerPickerVenueArea(
      id: id,
      label: label,
      kind: jStr(jGet(value, 'kind')) ?? 'zone',
      floorId: jStr(jGet(value, 'floorId')),
      note: jStr(jGet(value, 'note')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SeatLayerPickerVenueArea &&
      other.id == id &&
      other.kind == kind &&
      other.label == label &&
      other.floorId == floorId &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, kind, label, floorId, note);

  @override
  String toString() => 'SeatLayerPickerVenueArea($id, $label)';
}

/// The levels and areas of the 3D view, and the ones the buyer is at.
///
/// A list that offers no choice is empty.
@immutable
class SeatLayerPickerVenuePlaces {
  /// Creates the places.
  const SeatLayerPickerVenuePlaces({
    this.floors = const <FloorInfo>[],
    this.floorId,
    this.areas = const <SeatLayerPickerVenueArea>[],
    this.areaId,
  });

  /// The levels, lowest first.
  final List<FloorInfo> floors;

  /// The level shown alone; null while all of them are.
  final String? floorId;

  /// The zones, or the sections of a venue without zones.
  final List<SeatLayerPickerVenueArea> areas;

  /// The area last gone to; null once the camera went elsewhere.
  final String? areaId;

  /// Decode `snapshot.map.view3dPlaces`; null for none.
  static SeatLayerPickerVenuePlaces? fromJson(Object? value) {
    if (jObj(value) == null) return null;
    return SeatLayerPickerVenuePlaces(
      floors: List<FloorInfo>.unmodifiable(
        jListOf(jGet(value, 'floors'), FloorInfo.fromJson),
      ),
      floorId: jStr(jGet(value, 'floorId')),
      areas: List<SeatLayerPickerVenueArea>.unmodifiable(
        jListOf(jGet(value, 'areas'), SeatLayerPickerVenueArea.fromJson),
      ),
      areaId: jStr(jGet(value, 'areaId')),
    );
  }
}

/// What the picker's own controls read about the 3D view. Not exported.
extension PickerScenePlaces on SeatLayerPickerMapState {
  /// The places of the 3D view while the buyer looks at the venue.
  ///
  /// Null on the map, with a seat as the target, and with a page that does not
  /// name them. While they are there, the map's own column of buttons stands
  /// over the scene and the level button lists them.
  SeatLayerPickerVenuePlaces? get scenePlaces =>
      isVenue3D && view3DTargetSeatId == null ? view3DPlaces : null;

  /// Whether the floor strip has levels to offer.
  ///
  /// It draws nothing on a venue with one level, nor over the list of seats. A
  /// 3D view that names its places has them in the level button's list.
  bool get hasFloorStrip =>
      floors.length > 1 && !isList && !(isVenue3D && view3DPlaces != null);
}

/// The level shown alone, null while all of them are.
FloorInfo? pickerSceneFloor(SeatLayerPickerVenuePlaces places) =>
    places.floors.where((floor) => floor.id == places.floorId).firstOrNull;

/// The areas to list: without the sections of a level that is not on show.
List<SeatLayerPickerVenueArea> pickerSceneAreas(
  SeatLayerPickerVenuePlaces places,
) {
  final floor = pickerSceneFloor(places);
  return places.areas
      .where((area) =>
          area.floorId == null || floor == null || area.floorId == floor.id)
      .toList(growable: false);
}
