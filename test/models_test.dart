import 'package:flutter_test/flutter_test.dart';
import 'package:cinetrack_final/models/show.dart';
import 'package:cinetrack_final/models/booking.dart';
import 'package:cinetrack_final/models/episode.dart';
import 'package:cinetrack_final/providers/planner_provider.dart';
import 'package:cinetrack_final/providers/theme_provider.dart';
import 'package:cinetrack_final/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final show = Show.fromJson({'id': 1, 'name': 'Demo', 'rating': {'average': 8}, 'summary': '<p>Story</p>'});
  test('safe numeric rating and absent optional image', () { expect(show.rating, 8.0); expect(show.image, ''); expect(show.summary, 'Story'); expect(Show.fromJson(show.toJson()).id, 1); });
  test('booking price accepts integer and computes total', () { final b = Booking.fromJson({'id':'a','title':'Demo','seats':['A1','A2'],'time':'18:30','price':1800}); expect(b.total, 3600.0); });
  test('episode nullable metadata', () { final e = Episode.fromJson({'id': 8, 'name':'Pilot'}); expect(e.runtime, 0); });
  test('planner and theme persistence through new providers', () async { SharedPreferences.setMockInitialValues({}); final prefs = await SharedPreferences.getInstance(); final storage = StorageService(prefs); final p = PlannerProvider(storage); await p.toggleShow(show); await p.toggleEpisode(show, 8); await p.book(Booking(id:'x',title:'Demo',time:'15:00',seats:['A1'],price:1800)); await ThemeProvider(storage).setDark(false); final restored = PlannerProvider(storage); expect(restored.saved(1), true); expect(restored.watched(1,8), true); expect(restored.bookings.length, 1); expect(ThemeProvider(storage).dark, false); });
}
