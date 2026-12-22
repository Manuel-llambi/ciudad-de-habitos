// UI texts of the habit detail (drawer and card), built in one place with
// pure functions so they can be tested without pumping widgets.

/// Title of the drawer row.
const drawerTitle = 'Ver mis edificios';

/// "1 edificio" for 1, "{n} edificios" otherwise.
String buildingCountLabel(int count) =>
    count == 1 ? '$count edificio' : '$count edificios';

/// Screen reader label of the title row: "Ver mis edificios, 1 edificio".
String drawerTitleSemantics(int count) =>
    '$drawerTitle, ${buildingCountLabel(count)}';
