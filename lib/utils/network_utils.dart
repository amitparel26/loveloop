import 'package:connectivity_plus/connectivity_plus.dart';


class NetworkUtils {
  static final NetworkUtils _networkUtils = NetworkUtils();

  static NetworkUtils get networkUtilsInstance => _networkUtils;

  /// Checks if the device has any kind of network (WiFi/Mobile)
  //  Future<bool> isConnectedToNetwork() async {
  //   var connectivityResult = await Connectivity().checkConnectivity();
  //   return connectivityResult.contains(ConnectivityResult.none) ;
  // }

  /// Get network type as a string (e.g., 'WiFi', 'Mobile', 'None')
  Future<bool> isNetworkConnected() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }
}
