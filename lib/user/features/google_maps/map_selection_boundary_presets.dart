import 'domain/entities/location_coordinates_entity.dart';
import 'domain/entities/map_selection_boundary_entity.dart';

class MapSelectionBoundaryPresets {
  static final MapSelectionBoundaryEntity fayoumDeliveryArea =
      MapSelectionBoundaryEntity(
        outsideAreaMessage: 'Choose a location inside Fayoum.',
        points: [
          LocationCoordinatesEntity(
            latitude: 29.329483586008674,
            longitude: 30.843508020043373,
          ),
          LocationCoordinatesEntity(
            latitude: 29.325153953361852,
            longitude: 30.832521021366116,
          ),
          LocationCoordinatesEntity(
            latitude: 29.32064172635622,
            longitude: 30.82872334867716,
          ),
          LocationCoordinatesEntity(
            latitude: 29.31292990464223,
            longitude: 30.827351734042168,
          ),
          LocationCoordinatesEntity(
            latitude: 29.306343699513185,
            longitude: 30.82560393959284,
          ),
          LocationCoordinatesEntity(
            latitude: 29.30100262062721,
            longitude: 30.82998163998127,
          ),
          LocationCoordinatesEntity(
            latitude: 29.294999567041582,
            longitude: 30.83655539900064,
          ),
          LocationCoordinatesEntity(
            latitude: 29.293703357033287,
            longitude: 30.857072286307808,
          ),
          LocationCoordinatesEntity(
            latitude: 29.307801132819165,
            longitude: 30.871132425963875,
          ),
          LocationCoordinatesEntity(
            latitude: 29.322845832118585,
            longitude: 30.86992274969816,
          ),
          LocationCoordinatesEntity(
            latitude: 29.331068714077865,
            longitude: 30.86057759821415,
          ),
          LocationCoordinatesEntity(
            latitude: 29.331583151968537,
            longitude: 30.85120160132647,
          ),
        ],
      );
}
