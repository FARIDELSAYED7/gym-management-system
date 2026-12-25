import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../booking/data/booking_repository.dart';

class TrainerRepository {
  final SupabaseClient _c; TrainerRepository(this._c);
  Future<List<SessionBooking>> getAssignedSessions() async {
    final uid = _c.auth.currentUser?.id; if (uid==null) return [];
    final data = await _c.from('training_sessions').select('*, member:member_profiles!training_sessions_member_id_fkey(users(full_name))').eq('trainer_id', uid).order('start_at');
    return (data as List).map((e)=>SessionBooking.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<List<AvailabilitySlot>> getMyAvailability() async {
    final uid = _c.auth.currentUser?.id; if (uid==null) return [];
    final data = await _c.from('trainer_availability').select().eq('trainer_id', uid).order('start_at');
    return (data as List).map((e)=>AvailabilitySlot.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<void> addAvailability({required DateTime startAt, required DateTime endAt}) async {
    try {
      await _c.rpc('upsert_own_availability', params: {'p_availability_id': null, 'p_start_at': startAt.toUtc().toIso8601String(), 'p_end_at': endAt.toUtc().toIso8601String(), 'p_status':'published'});
    } on PostgrestException catch (e) { throw AppException(e.message, code:e.code); }
  }
  Future<void> deleteAvailability(String id) async {
    await _c.from('trainer_availability').delete().eq('availability_id', id);
  }
}
