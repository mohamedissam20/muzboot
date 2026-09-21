class PlacesAddresses {
  String? road;
  String? village;
  String? state;
  String? displayName;

  PlacesAddresses({
    this.road,
    this.village,
    this.state,
    this.displayName,
  });

  PlacesAddresses.fromJson(Map<String, dynamic> json){
    road = json["road"] == null ? "" : json["road"].toString();
    village = json["village"] == null ? "" : json["village"].toString();
    state = json["state"] == null ? "" : json["state"].toString();
    displayName = json["display_name"] == null ? "" : json["display_name"].toString();
  }
}