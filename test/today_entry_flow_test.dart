import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vakaliya_poultry/main.dart';
import 'package:vakaliya_poultry/presentation/providers/auth_state.dart';
import 'package:vakaliya_poultry/presentation/screens/daily/today_entry_screen.dart';
import 'package:vakaliya_poultry/presentation/widgets/app_sidebar.dart';

String _ymd(DateTime d) => d.toIso8601String().substring(0, 10);

/// A tiny in-memory stand-in for the Spring Boot API, with the same JSON shapes and the same
/// rules the real server applies (one log per flock per day, stock from logs).
/// A real 1x1 PNG.
const pngBase64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

class FakeBackend {
  final requests = <String>[];
  var imageRequests = 0;
  final logs = <Map<String, dynamic>>[];
  final stock = <Map<String, dynamic>>[
    {'entryId': 'STK-1', 'farmId': 'FRM-1', 'item': 'FEED', 'type': 'PURCHASE', 'quantity': 500.0,
     'date': _ymd(DateTime.now()), 'refId': null},
  ];
  final hatch = DateTime.now().subtract(const Duration(days: 151)); // week 22 today

  Map<String, dynamic> get flock => {
        'id': 'mongo-flock', 'flockId': 'FLK-1', 'farmId': 'FRM-1', 'batchName': 'A1', 'shedNo': '1',
        'breed': 'BV 300', 'hatchDate': _ymd(hatch), 'placementDate': _ymd(hatch), 'ageAtPlacementDays': 1,
        'initialBirds': 1000, 'currentBirds': 1000, 'status': 'RUNNING',
        'createdDate': '2026-01-01T10:00:00', 'updatedDate': '2026-01-01T10:00:00',
      };

  double _balance(String item, String? exclude) => stock
      .where((e) => e['item'] == item && (exclude == null || e['refId'] != exclude))
      .fold(0.0, (s, e) => s + (e['quantity'] as num).toDouble());

  Future<http.Response> handle(http.Request req) async {
    final path = req.url.path.replaceFirst('/api', '');
    requests.add('${req.method} $path');
    http.Response ok(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

    if (path == '/users/login') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      if (body['password'] != 'farm12345') return ok({'message': 'Invalid credentials'}, 401);
      return ok({'token': 'tkn', 'user': {'userId': 'USR-1', 'firstName': 'Asha', 'role': 'OWNER', 'email': ''}});
    }
    if (req.headers['Authorization'] != 'Bearer tkn') return ok({'message': 'Login required'}, 401);

    switch ('${req.method} $path') {
      case 'GET /users/me':
        return ok({'userId': 'USR-1', 'firstName': 'Asha', 'role': 'OWNER', 'email': '', 'phoneNumber': '9000000001'});
      case 'GET /farms':
        return ok([{'id': 'mongo-farm', 'farmId': 'FRM-1', 'farmName': 'Asha Farm', 'createdDate': '2026-01-01T10:00:00',
                    'photoId': 'img1'}]);
      case 'GET /images/img1':
        imageRequests++;
        return http.Response.bytes(base64Decode(pngBase64), 200, headers: {'content-type': 'image/png'});
      case 'GET /reports/dashboard':
        return ok({'runningFlocks': 1, 'totalBirds': 1000,
                   'todayEggRate': {'ratePerEgg': 5.8, 'region': 'Anand'},
                   'todayWeather': {'temperatureC': 30.0, 'condition': 'Sunny', 'weatherAdvice': 'ok'}});
      case 'GET /flocks':
        return ok([flock]);
      case 'GET /flocks/FLK-1':
        return ok(flock);
      case 'GET /daily-logs':
        return ok(logs);
      case 'GET /stock':
        return ok(stock);
      case 'GET /stock/balance':
        final ex = req.url.queryParameters['excludeRefId'];
        return ok({'farmId': 'FRM-1', 'feedKg': _balance('FEED', ex), 'eggs': _balance('EGG', ex).round()});
      case 'POST /daily-logs/upsert':
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        logs.removeWhere((l) => l['logDate'] == body['logDate']);
        final log = {...body, 'logId': 'LOG-${body['logDate']}'};
        logs.add(log);
        stock.removeWhere((e) => e['refId'] == log['logId']);
        stock.add({'entryId': 'C', 'farmId': 'FRM-1', 'flockId': 'FLK-1', 'item': 'FEED', 'type': 'CONSUMPTION',
                   'quantity': -(body['feedConsumedKg'] as num), 'date': body['logDate'], 'refId': log['logId']});
        stock.add({'entryId': 'P', 'farmId': 'FRM-1', 'flockId': 'FLK-1', 'item': 'EGG', 'type': 'PRODUCTION',
                   'quantity': body['eggsCollected'], 'date': body['logDate'], 'refId': log['logId']});
        return ok(log);
    }
    return ok({'message': 'not found'}, 404);
  }
}

/// Lets real async work (fake HTTP, SharedPreferences) finish between frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 10)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  // Full flow on a phone-sized screen: log in, open the flock, type two numbers, save, re-open and edit.
  testWidgets('login, today entry and stock go through the server', (tester) async {
    SharedPreferences.resetStatic(); // the instance is cached between tests
    rootBundle.clear(); // so is the translation file load
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    final server = FakeBackend();

    await tester.pumpWidget(VakaliyaPoultryApp(
      authState: AuthState(httpClient: MockClient(server.handle)),
    ));
    await settle(tester);

    // Wrong password shows the server's message; the right one opens the farms.
    await tester.enterText(find.widgetWithText(TextFormField, 'Mobile number or email'), '9000000001');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'wrong-pass');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await settle(tester);
    expect(find.text('Wrong mobile number / email or password.'), findsNothing); // server message wins
    expect(find.text('Invalid credentials'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'farm12345');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await settle(tester);
    expect(find.text('Asha Farm'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('auth_token'), 'tkn');

    await tester.tap(find.text('Asha Farm'));
    await settle(tester);
    await tester.tap(find.textContaining('A1').first);
    await settle(tester);
    expect(find.text('500.0 kg'), findsOneWidget); // feed stock from the server

    await tester.tap(find.text("Today's Entry"));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Mortality today'), '4');
    await tester.enterText(find.widgetWithText(TextField, 'Eggs collected today'), '900');
    await tester.pump();
    expect(find.text('996'), findsOneWidget);
    expect(find.textContaining('High mortality'), findsOneWidget);

    Future<void> save() async {
      await tester.scrollUntilVisible(find.text("Save today's entry"), 300,
          scrollable: find.descendant(of: find.byType(TodayEntryScreen), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
      final button = tester.widget<ButtonStyleButton>(find.ancestor(
          of: find.text("Save today's entry"), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)));
      expect(button.onPressed, isNotNull, reason: 'save button must be enabled');
      button.onPressed!();
      await settle(tester);
    }

    await save();
    final sent = server.logs.single;
    expect(sent['flockId'], 'FLK-1');
    expect(sent['logDate'], _ymd(DateTime.now()));
    expect(sent['mortalityCount'], 4);
    expect(sent['eggsCollected'], 900);
    expect(sent['feedSource'], 'standard');
    expect((sent['feedConsumedKg'] as num).toDouble(), closeTo(105 * 996 / 1000, 0.01));
    expect(find.text('900'), findsWidgets); // egg stock card on the flock screen

    // Re-open: today's numbers are pre-filled; changing eggs replaces the day, nothing doubles.
    await tester.tap(find.text("Today's Entry"));
    await settle(tester);
    expect(find.widgetWithText(TextField, 'Eggs collected today'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Eggs collected today'), '950');
    await tester.pump();
    await save();
    expect(server.logs, hasLength(1));
    expect(server.logs.single['eggsCollected'], 950);
    expect(find.text('950'), findsWidgets);
    expect(server.requests.where((r) => r.startsWith('POST /daily-logs/upsert')), hasLength(2));
    tester.view.reset();
  });

  testWidgets('expired login sends the user back to the login screen', (tester) async {
    SharedPreferences.resetStatic(); // the instance is cached between tests
    rootBundle.clear(); // so is the translation file load
    SharedPreferences.setMockInitialValues({
      'auth_token': 'old-token',
      'auth_user': jsonEncode({'userId': 'USR-1', 'firstName': 'Asha', 'role': 'OWNER', 'email': ''}),
    });
    final server = FakeBackend();
    await tester.pumpWidget(VakaliyaPoultryApp(authState: AuthState(httpClient: MockClient(server.handle))));
    await settle(tester);
    expect(find.widgetWithText(ElevatedButton, 'Log in'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('auth_token'), isNull);
  });
  Future<void> loggedIn(WidgetTester tester, Size size) async {
    SharedPreferences.resetStatic();
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'auth_token': 'tkn',
      'auth_user': jsonEncode({'userId': 'USR-1', 'firstName': 'Asha', 'role': 'OWNER', 'phoneNumber': '9000000001', 'email': ''}),
    });
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    await tester.pumpWidget(VakaliyaPoultryApp(authState: AuthState(httpClient: MockClient(FakeBackend().handle))));
    await settle(tester);
    expect(find.text('Asha Farm'), findsOneWidget);
  }

  testWidgets('phone: settings open as a sidebar, log out from it', (tester) async {
    await loggedIn(tester, const Size(390, 844));
    expect(find.text('Log out'), findsNothing); // hidden until the menu is opened
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Asha'), findsOneWidget);
    expect(find.textContaining('9000000001'), findsOneWidget);
    expect(find.text('हिंदी').evaluate().isNotEmpty || find.textContaining('Hindi').evaluate().isNotEmpty, isTrue);
    expect(find.text('Upload old phone data'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Log out'), 200, scrollable: find.descendant(of: find.byType(Drawer), matching: find.byType(Scrollable)));
    await tester.ensureVisible(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing); // closed before the dialog
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log out'));
    await settle(tester);
    expect(find.widgetWithText(ElevatedButton, 'Log in'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('auth_token'), isNull);
    tester.view.reset();
  });

  testWidgets('farm photo is loaded with the login token and shown', (tester) async {
    await loggedIn(tester, const Size(390, 844));
    final farmTile = find.ancestor(of: find.text('Asha Farm'), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: farmTile, matching: find.byType(Image)), findsOneWidget);
    tester.view.reset();
  });

  testWidgets('wide screen: the sidebar stays open next to the farms', (tester) async {
    await loggedIn(tester, const Size(1280, 800));
    expect(find.byTooltip('Open navigation menu'), findsNothing);
    expect(find.text('Upload old phone data'), findsOneWidget); // visible without opening anything
    await tester.scrollUntilVisible(find.text('Log out'), 200,
        scrollable: find.descendant(of: find.byType(AppSidebar), matching: find.byType(Scrollable)));
    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Asha Farm'), findsOneWidget);
    tester.view.reset();
  });
}
