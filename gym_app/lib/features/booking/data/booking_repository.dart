import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';

class TrainerProfile {
  final String id; final String fullName; final String specialization; final String? bio; final bool isActive;
  TrainerProfile({required this.id,required this.fullName,required this.specialization,this.bio,required this.isActive});
  factory TrainerProfile.fromMap(Map<String,dynamic> m){
    final u = (m['users'] as Map?) ?? {};
    return TrainerProfile(id:m['user_id'] as String, fullName:(u['full_name']??'Trainer') as String, specialization:(m['specialization']??'') as String, bio:m['bio'] as String?, isActive:(m['is_active']??true) as bool);
  }
}
class AvailabilitySlot {
  final String id; final String trainerId; final DateTime startAt; final DateTime endAt;
  AvailabilitySlot({required this.id,required this.trainerId,required this.startAt,required this.endAt});
  factory AvailabilitySlot.fromMap(Map<String,dynamic> m)=>AvailabilitySlot(id:m['availability_id'] as String, trainerId:m['trainer_id'] as String, startAt:DateTime.parse(m['start_at']), endAt:DateTime.parse(m['end_at']));
}
class SessionBooking {
  final String id; final String trainerId; final String memberId; final DateTime startAt; final DateTime endAt; final String status; final String? trainerName; final String? memberName;
  SessionBooking({required this.id,required this.trainerId,required this.memberId,required this.startAt,required this.endAt,required this.status,this.trainerName,this.memberName});
  factory SessionBooking.fromMap(Map<String,dynamic> m){
    final t = (m['trainer'] as Map?)?['users'] as Map?; final mem = (m['member'] as Map?)?['users'] as Map?;
    return SessionBooking(id:m['session_id'] as String, trainerId:m['trainer_id'] as String, memberId:m['member_id'] as String, startAt:DateTime.parse(m['start_at']), endAt:DateTime.parse(m['end_at']), status:(m['status']??'booked') as String, trainerName:t?['full_name'] as String?, memberName:mem?['full_name'] as String?);
  }
}

class BookingRepository {
  final SupabaseClient _c; BookingRepository(this._c);
  Future<List<TrainerProfile>> getActiveTrainers() async {
    final data = await _c.from('trainer_profiles').select('user_id,specialization,bio,is_active,users!inner(full_name)').eq('is_active', true);
    return (data as List).map((e)=>TrainerProfile.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<TrainerProfile?> getTrainer(String id) async {
    final data = await _c.from('trainer_profiles').select('user_id,specialization,bio,is_active,users!inner(full_name)').eq('user_id', id).maybeSingle();
    if (data==null) return null; return TrainerProfile.fromMap(Map<String,dynamic>.from(data));
  }
  Future<List<AvailabilitySlot>> getTrainerAvailability(String trainerId) async {
    final data = await _c.from('trainer_availability').select().eq('trainer_id', trainerId).eq('status','published').gte('start_at', DateTime.now().toUtc().toIso8601String()).order('start_at');
    return (data as List).map((e)=>AvailabilitySlot.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<void> bookSession({required String trainerId, required DateTime startAt, required DateTime endAt}) async {
    try {
      await _c.rpc('create_training_booking', params: {'p_trainer_id': trainerId, 'p_start_at': startAt.toUtc().toIso8601String(), 'p_end_at': endAt.toUtc().toIso8601String()});
    } on PostgrestException catch (e) {
      throw AppException(e.message, code: e.code, cause: e);
    }
  }
  Future<List<SessionBooking>> getMyMemberSessions() async {
    final uid = _c.auth.currentUser?.id; if (uid==null) return [];
    final data = await _c.from('training_sessions').select('*, trainer:trainer_profiles!training_sessions_trainer_id_fkey(users(full_name))').eq('member_id', uid).order('start_at', ascending:false);
    return (data as List).map((e)=>SessionBooking.fromMap(Map<String,dynamic>.from(e))).toList();
  }
}
