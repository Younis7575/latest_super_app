import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;
import 'package:url_launcher/url_launcher_string.dart';

/// Draws every `GoogleMap` widget of the app with OpenStreetMap data from OpenFreeMap, which needs
/// no key and no card. The screens stay as they are: they keep using google_maps_flutter, and only
/// what is behind it changes (see main.dart). Without that line there, Google Maps is back.
///
/// Markers, polylines, the camera, padding, taps and "my location" work. Dragging a marker, circles, polygons, tile
/// overlays, satellite, traffic and Google's own styles are not drawn; the app has no use for them.
class OpenMap extends GoogleMapsFlutterPlatform {
  static const styleUrl = "https://tiles.openfreemap.org/styles/liberty";

  final Map<int, _OpenMapViewState> _maps = {};
  final StreamController<MapEvent<Object?>> _events =
      StreamController.broadcast();

  Stream<T> _on<T extends MapEvent<Object?>>(int mapId) => _events.stream
      .where((event) => event is T && event.mapId == mapId)
      .cast<T>();

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    return _OpenMapView(
      platform: this,
      mapId: creationId,
      onCreated: onPlatformViewCreated,
      widgetConfiguration: widgetConfiguration,
      configuration: mapConfiguration,
      objects: mapObjects,
    );
  }

  @override
  Future<void> init(int mapId) async {}

  @override
  void dispose({required int mapId}) {}

  /// Only what changed; a build still carries the old settings.
  @override
  Future<void> updateMapConfiguration(MapConfiguration configuration,
          {required int mapId}) async =>
      _maps[mapId]?.changeConfiguration(configuration);

  // The view gets the new markers and lines with every build, so these have nothing to do.
  @override
  Future<void> updateMarkers(MarkerUpdates markerUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updatePolylines(PolylineUpdates polylineUpdates,
      {required int mapId}) async {}

  // Not drawn, see above.
  @override
  Future<void> updatePolygons(PolygonUpdates polygonUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateCircles(CircleUpdates circleUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateHeatmaps(HeatmapUpdates heatmapUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateTileOverlays(
      {required Set<TileOverlay> newTileOverlays, required int mapId}) async {}
  @override
  Future<void> updateClusterManagers(
      ClusterManagerUpdates clusterManagerUpdates,
      {required int mapId}) async {}
  @override
  Future<void> updateGroundOverlays(GroundOverlayUpdates groundOverlayUpdates,
      {required int mapId}) async {}
  @override
  Future<void> clearTileCache(TileOverlayId tileOverlayId,
      {required int mapId}) async {}
  @override
  Future<void> setMapStyle(String? mapStyle, {required int mapId}) async {}

  @override
  Future<void> animateCamera(CameraUpdate cameraUpdate,
      {required int mapId}) async {
    // Google's call returns at once, it does not wait for the movement to end.
    unawaited(_maps[mapId]?.moveTo(cameraUpdate, animated: true));
  }

  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate,
          {required int mapId}) async =>
      _maps[mapId]?.moveTo(cameraUpdate, animated: false);

  @override
  Future<LatLngBounds> getVisibleRegion({required int mapId}) async {
    final region = await _maps[mapId]?.controller?.getVisibleRegion();
    if (region == null) {
      return LatLngBounds(
          southwest: const LatLng(0, 0), northeast: const LatLng(0, 0));
    }
    return LatLngBounds(
      southwest: _fromMl(region.southwest),
      northeast: _fromMl(region.northeast),
    );
  }

  @override
  Future<ScreenCoordinate> getScreenCoordinate(LatLng latLng,
      {required int mapId}) async {
    final point =
        await _maps[mapId]?.controller?.toScreenLocation(_toMl(latLng));
    return ScreenCoordinate(
        x: point?.x.round() ?? 0, y: point?.y.round() ?? 0);
  }

  @override
  Future<LatLng> getLatLng(ScreenCoordinate screenCoordinate,
      {required int mapId}) async {
    final position = await _maps[mapId]?.controller?.toLatLng(
        Point(screenCoordinate.x.toDouble(), screenCoordinate.y.toDouble()));
    return position == null ? const LatLng(0, 0) : _fromMl(position);
  }

  @override
  Future<double> getZoomLevel({required int mapId}) async =>
      _googleZoom(_maps[mapId]?.controller?.cameraPosition?.zoom ?? 0);

  @override
  Future<void> showMarkerInfoWindow(MarkerId markerId,
          {required int mapId}) async =>
      _maps[mapId]?.showInfo(markerId);

  @override
  Future<void> hideMarkerInfoWindow(MarkerId markerId,
          {required int mapId}) async =>
      _maps[mapId]?.hideInfo(markerId);

  @override
  Future<bool> isMarkerInfoWindowShown(MarkerId markerId,
          {required int mapId}) async =>
      _maps[mapId]?._infoFor == markerId;

  @override
  Future<Uint8List?> takeSnapshot({required int mapId}) async => null;

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      _on(mapId);
  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) => _on(mapId);
  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) => _on(mapId);
  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) => _on(mapId);
  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      _on(mapId);
  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      _on(mapId);
  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) => _on(mapId);
  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      _on(mapId);
  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) => _on(mapId);
  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) => _on(mapId);
  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) => _on(mapId);
  @override
  Stream<MapTapEvent> onTap({required int mapId}) => _on(mapId);
  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) => _on(mapId);
  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) => _on(mapId);
  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      _on(mapId);
}

ml.LatLng _toMl(LatLng p) => ml.LatLng(p.latitude, p.longitude);
LatLng _fromMl(ml.LatLng p) => LatLng(p.latitude, p.longitude);

// MapLibre counts zoom in tiles of 512 pixels and Google in tiles of 256: the same view is one less.
double _mlZoom(double googleZoom) => max(0, googleZoom - 1);
double _googleZoom(double mlZoom) => mlZoom + 1;

ml.CameraPosition _toMlCamera(CameraPosition p) => ml.CameraPosition(
      target: _toMl(p.target),
      zoom: _mlZoom(p.zoom),
      tilt: p.tilt,
      bearing: p.bearing,
    );

String _hex(Color color) =>
    "#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, "0")}";

class _OpenMapView extends StatefulWidget {
  const _OpenMapView({
    required this.platform,
    required this.mapId,
    required this.onCreated,
    required this.widgetConfiguration,
    required this.configuration,
    required this.objects,
  });

  final OpenMap platform;
  final int mapId;
  final PlatformViewCreatedCallback onCreated;
  final MapWidgetConfiguration widgetConfiguration;
  final MapConfiguration configuration;
  final MapObjects objects;

  @override
  State<_OpenMapView> createState() => _OpenMapViewState();
}

class _OpenMapViewState extends State<_OpenMapView> {
  static const _markerLayer = "app-markers";

  ml.MapLibreMapController? controller;
  bool _styleReady = false;

  /// What is on the map now.
  final Map<MarkerId, Marker> _markers = {};
  final Map<PolylineId, Polyline> _polylines = {};
  final Map<PolylineId, ml.Line> _lines = {};
  final Map<BitmapDescriptor, String> _icons = {};
  bool _syncing = false;
  bool _syncAgain = false;

  late MapConfiguration _configuration = widget.configuration;
  EdgeInsets _padding = EdgeInsets.zero;
  MarkerId? _infoFor;
  Offset? _infoAt;

  void _send(MapEvent<Object?> event) => widget.platform._events.add(event);

  @override
  void initState() {
    super.initState();
    widget.platform._maps[widget.mapId] = this;
  }

  @override
  void didUpdateWidget(_OpenMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    widget.platform._maps.remove(widget.mapId);
    super.dispose();
  }

  void changeConfiguration(MapConfiguration changes) {
    setState(() => _configuration = _configuration.applyDiff(changes));
    _applyPadding();
  }

  void _applyPadding() {
    final padding = _configuration.padding ?? EdgeInsets.zero;
    if (controller == null || padding == _padding) return;
    _padding = padding;
    controller!
        .updateContentInsets(padding)
        .catchError((error) => debugPrint("map padding ==> $error"));
  }

  Future<void> moveTo(CameraUpdate update, {required bool animated}) async {
    final target = _camera(update);
    final map = controller;
    if (target == null || map == null) return;
    try {
      animated
          ? await map.animateCamera(target,
              duration: const Duration(milliseconds: 500))
          : await map.moveCamera(target);
    } catch (error) {
      debugPrint("map camera ==> $error");
    }
  }

  ml.CameraUpdate? _camera(CameraUpdate update) {
    switch (update) {
      case CameraUpdateNewCameraPosition():
        return ml.CameraUpdate.newCameraPosition(
            _toMlCamera(update.cameraPosition));
      case CameraUpdateNewLatLng():
        return ml.CameraUpdate.newLatLng(_toMl(update.latLng));
      case CameraUpdateNewLatLngZoom():
        return ml.CameraUpdate.newLatLngZoom(
            _toMl(update.latLng), _mlZoom(update.zoom));
      case CameraUpdateNewLatLngBounds():
        return ml.CameraUpdate.newLatLngBounds(
          ml.LatLngBounds(
            southwest: _toMl(update.bounds.southwest),
            northeast: _toMl(update.bounds.northeast),
          ),
          left: update.padding,
          top: update.padding,
          right: update.padding,
          bottom: update.padding,
        );
      case CameraUpdateScrollBy():
        return ml.CameraUpdate.scrollBy(update.dx, update.dy);
      case CameraUpdateZoomBy():
        return ml.CameraUpdate.zoomBy(update.amount, update.focus);
      case CameraUpdateZoomTo():
        return ml.CameraUpdate.zoomTo(_mlZoom(update.zoom));
      case CameraUpdateZoomIn():
        return ml.CameraUpdate.zoomIn();
      case CameraUpdateZoomOut():
        return ml.CameraUpdate.zoomOut();
      default:
        return null;
    }
  }

  void _onCreated(ml.MapLibreMapController map) {
    controller = map;
    map.onFeatureTapped.add((point, position, id, layerId, annotation) {
      if (layerId == _markerLayer) _markerTapped(MarkerId(id));
    });
    map.onLineTapped.add((line) {
      for (final entry in _lines.entries) {
        if (entry.value.id == line.id) {
          _send(PolylineTapEvent(widget.mapId, entry.key));
        }
      }
    });
    _applyPadding();
    widget.onCreated(widget.mapId);
  }

  Future<void> _onStyleLoaded() async {
    // A new style starts empty.
    _markers.clear();
    _polylines.clear();
    _lines.clear();
    _icons.clear();
    // The markers have a layer of their own. MapLibre's ready-made one numbers its markers, and then only
    // the last of them is drawn (0.28.1 on iOS). Here the order in the list decides which lies on top.
    await controller?.addGeoJsonSource(
        _markerLayer, ml.buildFeatureCollection([]),
        promoteId: "id");
    await controller?.addSymbolLayer(
      _markerLayer,
      _markerLayer,
      const ml.SymbolLayerProperties(
        iconImage: ["get", "icon"],
        iconAnchor: ["get", "anchor"],
        iconRotate: ["get", "rotation"],
        iconOpacity: ["get", "opacity"],
        // Google never hides a marker because it touches another one.
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
    );
    _styleReady = true;
    _sync();
  }

  /// Brings the map in line with the markers and lines of the last build, one round at a time.
  Future<void> _sync() async {
    if (!_styleReady || controller == null) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    do {
      _syncAgain = false;
      try {
        await _syncLines();
        await _syncMarkers();
        if (_infoFor != null) await _placeInfo();
      } catch (error) {
        debugPrint("map objects ==> $error");
      }
    } while (_syncAgain && mounted);
    _syncing = false;
  }

  Future<void> _syncLines() async {
    final wanted = {
      for (final line in widget.objects.polylines)
        if (line.visible && line.points.length > 1) line.polylineId: line,
    };
    for (final id in _lines.keys.toList()) {
      if (!wanted.containsKey(id)) {
        _polylines.remove(id);
        await controller!.removeLine(_lines.remove(id)!);
      }
    }
    for (final line in wanted.values) {
      final old = _polylines[line.polylineId];
      if (old == line) continue;
      final options = ml.LineOptions(
        geometry: line.points.map(_toMl).toList(),
        lineColor: _hex(line.color),
        lineOpacity: line.color.a,
        lineWidth: line.width.toDouble(),
        lineJoin: "round",
      );
      if (old == null) {
        _lines[line.polylineId] = await controller!.addLine(options);
      } else {
        await controller!.updateLine(_lines[line.polylineId]!, options);
      }
      // The app adds to the same list of points later on, so keep a copy to compare with.
      _polylines[line.polylineId] =
          line.copyWith(pointsParam: List.of(line.points));
    }
  }

  Future<void> _syncMarkers() async {
    final wanted = {
      for (final marker in widget.objects.markers)
        if (marker.visible) marker.markerId: marker,
    };
    if (mapEquals(wanted, _markers)) return;
    // As with Google, the southern one of two markers lies on top.
    final ordered = wanted.values.toList()
      ..sort((a, b) => a.zIndexInt != b.zIndexInt
          ? a.zIndexInt.compareTo(b.zIndexInt)
          : b.position.latitude.compareTo(a.position.latitude));
    final features = [
      for (final marker in ordered)
        {
          "type": "Feature",
          "id": marker.markerId.value,
          "properties": {
            "id": marker.markerId.value,
            "icon": await _icon(marker.icon),
            "anchor": _anchor(marker.anchor),
            "rotation": marker.rotation,
            "opacity": marker.alpha,
          },
          "geometry": {
            "type": "Point",
            "coordinates": [marker.position.longitude, marker.position.latitude],
          },
        },
    ];
    await controller!.setGeoJsonSource(
        _markerLayer, ml.buildFeatureCollection(features));
    _markers
      ..clear()
      ..addAll(wanted);
  }

  /// The nearest of the nine anchors MapLibre has.
  String _anchor(Offset anchor) {
    final y = anchor.dy < 0.25 ? "top" : (anchor.dy > 0.75 ? "bottom" : "");
    final x = anchor.dx < 0.25 ? "left" : (anchor.dx > 0.75 ? "right" : "");
    if (x.isEmpty && y.isEmpty) return "center";
    return x.isEmpty ? y : (y.isEmpty ? x : "$y-$x");
  }

  Future<String> _icon(BitmapDescriptor icon) async {
    final known = _icons[icon];
    if (known != null) return known;
    final name = "app-icon-${_icons.length}";
    final screen = View.of(context).devicePixelRatio;
    Uint8List? bytes;
    var pixelRatio = 1.0;
    try {
      switch (icon) {
        case BytesBitmap():
          bytes = icon.byteData;
          pixelRatio = icon.size == null
              ? screen
              : (await _ratioFor(bytes, icon.size!.width, null))!;
        case AssetImageBitmap():
          bytes = await _asset(icon.name);
          pixelRatio = icon.size == null
              ? icon.scale
              : (await _ratioFor(bytes, icon.size!.width, null))!;
        case AssetBitmap():
          bytes = await _asset(icon.name);
        case BytesMapBitmap():
          bytes = icon.byteData;
          pixelRatio = await _ratioFor(bytes, icon.width, icon.height) ??
              icon.imagePixelRatio;
        case AssetMapBitmap():
          bytes = await _asset(icon.assetName);
          pixelRatio = await _ratioFor(bytes, icon.width, icon.height) ??
              icon.imagePixelRatio;
        default:
          break;
      }
    } catch (error) {
      debugPrint("map icon ==> $error");
      bytes = null;
    }
    if (bytes == null) {
      final hue = icon is DefaultMarker ? icon.hue?.toDouble() ?? 0 : 0.0;
      bytes = await _pin(hue, screen);
      pixelRatio = screen;
    }
    await controller!.addImage(name, bytes, false, pixelRatio);
    return _icons[icon] = name;
  }

  Future<Uint8List> _asset(String name) async =>
      (await rootBundle.load(name)).buffer.asUint8List();

  /// How many image pixels go into one point to get the asked size, or null when none was asked.
  Future<double?> _ratioFor(
      Uint8List bytes, double? width, double? height) async {
    if (width == null && height == null) return null;
    final image = (await (await ui.instantiateImageCodec(bytes)).getNextFrame())
        .image;
    return width != null ? image.width / width : image.height / height!;
  }

  /// The usual drop-shaped pin, 27 by 41 points.
  Future<Uint8List> _pin(double hue, double scale) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    final color = HSVColor.fromAHSV(1, hue % 360, 0.78, 0.92).toColor();
    final shape = Path()
      ..moveTo(13.5, 40)
      ..cubicTo(12.5, 29, 1, 24, 1, 13.5)
      ..arcToPoint(const Offset(26, 13.5),
          radius: const Radius.circular(12.5))
      ..cubicTo(26, 24, 14.5, 29, 13.5, 40)
      ..close();
    canvas
      ..drawPath(shape, Paint()..color = color)
      ..drawPath(
          shape,
          Paint()
            ..color = Color.lerp(color, Colors.black, 0.35)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1)
      ..drawCircle(const Offset(13.5, 13.5), 4.5,
          Paint()..color = Color.lerp(color, Colors.black, 0.55)!);
    final image = await recorder
        .endRecording()
        .toImage((27 * scale).ceil(), (41 * scale).ceil());
    return (await image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  void _markerTapped(MarkerId id) {
    _send(MarkerTapEvent(widget.mapId, id));
    final marker = _markers[id];
    if (marker == null || marker.consumeTapEvents) return;
    moveTo(CameraUpdate.newLatLng(marker.position), animated: true);
    showInfo(id);
  }

  Future<void> showInfo(MarkerId id) async {
    if ((_markers[id]?.infoWindow.title ?? "").isEmpty) return hideInfo(null);
    _infoFor = id;
    await _placeInfo();
  }

  void hideInfo(MarkerId? id) {
    if (_infoFor == null || (id != null && id != _infoFor)) return;
    setState(() => _infoFor = _infoAt = null);
  }

  Future<void> _placeInfo() async {
    final marker = _markers[_infoFor];
    if (marker == null) return hideInfo(null);
    final point = await controller?.toScreenLocation(_toMl(marker.position));
    if (!mounted || point == null || _infoFor != marker.markerId) return;
    // Android counts in screen pixels here, iOS in points.
    final ratio = Theme.of(context).platform == TargetPlatform.android
        ? View.of(context).devicePixelRatio
        : 1.0;
    setState(() => _infoAt = Offset(point.x / ratio, point.y / ratio));
  }

  Future<void> _goToMe() async {
    try {
      final me = await controller?.requestMyLocationLatLng();
      if (me != null) {
        await moveTo(CameraUpdate.newLatLngZoom(_fromMl(me), 16),
            animated: true);
      }
    } catch (error) {
      debugPrint("map my location ==> $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _configuration;
    final padding = c.padding ?? EdgeInsets.zero;
    final bounds = c.cameraTargetBounds?.bounds;
    final zoom = c.minMaxZoomPreference;
    final info = _markers[_infoFor]?.infoWindow;

    return Stack(
      children: [
        ml.MapLibreMap(
          styleString: OpenMap.styleUrl,
          initialCameraPosition:
              _toMlCamera(widget.widgetConfiguration.initialCameraPosition),
          gestureRecognizers: widget.widgetConfiguration.gestureRecognizers,
          trackCameraPosition: true,
          // The credit below stands in for the small "i" button.
          attributionEnabled: false,
          compassEnabled: c.compassEnabled ?? true,
          compassViewPosition: ml.CompassViewPosition.topLeft,
          compassViewMargins:
              Point(12 + padding.left, 12 + padding.top),
          myLocationEnabled: c.myLocationEnabled ?? false,
          rotateGesturesEnabled: c.rotateGesturesEnabled ?? true,
          scrollGesturesEnabled: c.scrollGesturesEnabled ?? true,
          zoomGesturesEnabled: c.zoomGesturesEnabled ?? true,
          tiltGesturesEnabled: c.tiltGesturesEnabled ?? true,
          cameraTargetBounds: bounds == null
              ? ml.CameraTargetBounds.unbounded
              : ml.CameraTargetBounds(ml.LatLngBounds(
                  southwest: _toMl(bounds.southwest),
                  northeast: _toMl(bounds.northeast),
                )),
          minMaxZoomPreference: ml.MinMaxZoomPreference(
            zoom?.minZoom == null ? null : _mlZoom(zoom!.minZoom!),
            zoom?.maxZoom == null ? null : _mlZoom(zoom!.maxZoom!),
          ),
          annotationConsumeTapEvents: const [ml.AnnotationType.line],
          annotationOrder: const [
            ml.AnnotationType.line,
          ],
          onMapCreated: _onCreated,
          onStyleLoadedCallback: () => _onStyleLoaded().catchError(
              (error) => debugPrint("map style ==> $error")),
          // Like Google, silent while the map is still loading: some screens are not ready for it then.
          onCameraMoveStarted: (_) {
            if (_styleReady) _send(CameraMoveStartedEvent(widget.mapId));
          },
          onCameraMove: (p) {
            if (!_styleReady) return;
            _send(CameraMoveEvent(
              widget.mapId,
              CameraPosition(
                target: _fromMl(p.target),
                zoom: _googleZoom(p.zoom),
                tilt: p.tilt,
                bearing: p.bearing,
              ),
            ));
            if (_infoFor != null) _placeInfo();
          },
          onCameraIdle: () {
            if (_styleReady) _send(CameraIdleEvent(widget.mapId));
          },
          onMapClick: (_, position) {
            hideInfo(null);
            _send(MapTapEvent(widget.mapId, _fromMl(position)));
          },
          onMapLongClick: (_, position) =>
              _send(MapLongPressEvent(widget.mapId, _fromMl(position))),
        ),

        // The licence of the map asks for this credit.
        Positioned(
          left: 4 + padding.left,
          bottom: 2 + padding.bottom,
          child: GestureDetector(
            onTap: () => launchUrlString(
              "https://www.openstreetmap.org/copyright",
              mode: LaunchMode.externalApplication,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: Colors.white70,
              child: const Text(
                "OpenFreeMap © OpenMapTiles Data from OpenStreetMap",
                style: TextStyle(fontSize: 8, color: Colors.black87),
              ),
            ),
          ),
        ),

        if ((c.myLocationEnabled ?? false) &&
            (c.myLocationButtonEnabled ?? true))
          Positioned(
            right: 10 + padding.right,
            bottom: 18 + padding.bottom,
            child: Semantics(
              label: "My location",
              button: true,
              child: Material(
                color: Colors.white,
                elevation: 3,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _goToMe,
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Icon(Icons.my_location, color: Colors.black54),
                  ),
                ),
              ),
            ),
          ),

        if (info != null && _infoAt != null)
          Positioned(
            left: _infoAt!.dx,
            top: _infoAt!.dy - 44,
            child: FractionalTranslation(
              translation: const Offset(-0.5, -1),
              child: GestureDetector(
                onTap: () {
                  _send(InfoWindowTapEvent(widget.mapId, _infoFor!));
                },
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 220),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(blurRadius: 4, color: Colors.black26),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(info.title!,
                          style: const TextStyle(
                              color: Colors.black,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      if ((info.snippet ?? "").isNotEmpty)
                        Text(info.snippet!,
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
