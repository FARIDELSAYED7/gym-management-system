import 'package:supabase_flutter/supabase_flutter.dart';

class GymScheduleRow {
  final String id; final int dayOfWeek; final String? opensAt; final String? closesAt; final bool isClosed; final DateTime? effectiveFrom; final DateTime? effectiveTo;
  GymScheduleRow({required this.id,required this.dayOfWeek,this.opensAt,this.closesAt,required this.isClosed,this.effectiveFrom,this.effectiveTo});
  factory GymScheduleRow.fromMap(Map<String,dynamic> m)=>GymScheduleRow(
    id:m['schedule_id'] as String, dayOfWeek:(m['day_of_week']??0) as int, opensAt:m['opens_at'] as String?, closesAt:m['closes_at'] as String?, isClosed:(m['is_closed']??false) as bool,
    effectiveFrom: m['effective_from']==null?null:DateTime.parse(m['effective_from']), effectiveTo: m['effective_to']==null?null:DateTime.parse(m['effective_to']),
  );
}

class ScheduleRepository {
  final SupabaseClient _c; ScheduleRepository(this._c);
  Future<List<GymScheduleRow>> getSchedule() async {
    final data = await _c.from('gym_schedule').select().order('day_of_week').order('effective_from');
    return (data as List).map((e)=>GymScheduleRow.fromMap(Map<String,dynamic>.from(e))).toList();
  }
}
