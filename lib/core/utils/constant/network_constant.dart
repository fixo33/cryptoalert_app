const String apiUrl = "http://192.168.100.184:3000/";
const String apiKey = "WiRqmPm4mBO4ssOsQL7uWDS0lJO4KviJ";

String get loginPath {
  return "/auth/login";
}

String get registerPath {
  return "/auth/register";
}

String planPath(String? id) {
  return id != null ? "/plans/$id" : "/plans";
}

String userPath(String? id) {
  return id != null ? "/users/$id" : "/users";
}