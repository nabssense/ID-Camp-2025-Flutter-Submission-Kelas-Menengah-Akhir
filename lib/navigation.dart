enum NavigationRoute {
  mainRoute('/'),
  detailRoute("/detail"),
  searchInputRoute("/search-input"),
  searchResultRoute("/search-result"),
  favoriteRoute("/favorite"),
  dailyRoutineRoute("/daily-routine"),
  settingsRoute("/settings");

  const NavigationRoute(this.name);
  final String name;
}
