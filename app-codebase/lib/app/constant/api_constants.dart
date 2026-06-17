class ApiConstants {
  static const String baseUrl = "http://172.252.13.97:8029";
  
  static const String uploadEndpoint = "/api/upload";
  static const String regenerateEndpoint = "/api/regenerate";
  static const String downloadEndpoint = "/api/download";
  static const String originalsEndpoint = "/api/originals";
  static const String downloadedFacesEndpoint = "/api/downloaded-faces";
  
  static const String deviceIdHeader = "x-device-id";
  static const String contentTypeHeader = "Content-Type";
  static const String multipartFormData = "multipart/form-data";
  
  static const int connectionTimeout = 60;
  static const int receiveTimeout = 120;
  static const int uploadTimeout = 180;
}
