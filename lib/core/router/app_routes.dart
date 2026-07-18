class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const home = '/home';
  static const levels = '/levels';
  static const play = '/play/:levelId';
  static const shop = '/shop';
  static const events = '/events';
  static const spin = '/events/spin';
  static const settings = '/settings';

  static String playPath(int levelId) => '/play/$levelId';
}
