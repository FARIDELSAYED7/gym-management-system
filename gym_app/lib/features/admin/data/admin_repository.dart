import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../membership/data/membership_repository.dart';

class AdminUserRow {
  final String id; final String fullName; final String email; final String role; final String status; final String? phone;
  AdminUserRow({required this.id,required this.fullName,required this.email,required this.role,required this.status,this.phone});
  factory AdminUserRow.fromMap(Map<String,dynamic> m)=>AdminUserRow(id:m['user_id'], fullName:m['full_name']??'', email:m['email']??'', role:m['role']??'', status:m['status']??'active', phone:m['phone']);
}

class AdminRepository {
  final SupabaseClient _c; AdminRepository(this._c);

  Future<List<AdminUserRow>> getMembers() async {
    final data = await _c.from('users').select().eq('role','member').order('created_at', ascending:false);
    return (data as List).map((e)=>AdminUserRow.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<List<AdminUserRow>> getTrainers() async {
    final data = await _c.from('users').select().eq('role','trainer').order('created_at', ascending:false);
    return (data as List).map((e)=>AdminUserRow.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<void> setUserStatus(String userId, String status) async {
    await _c.from('users').update({'status': status}).eq('user_id', userId);
  }
  Future<List<Plan>> getPlans() async {
    final data = await _c.from('membership_plans').select().order('created_at', ascending:false);
    return (data as List).map((e)=>Plan.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<void> upsertPlan({String? id, required String name, required String description, required int durationDays, required double price, required String currency, required List<String> facilities, required bool isActive}) async {
    final payload = {'name':name,'description':description,'duration_days':durationDays,'price':price,'currency_code':currency,'facilities':facilities,'is_active':isActive};
    if (id==null) {
      await _c.from('membership_plans').insert(payload);
    } else {
      await _c.from('membership_plans').update(payload).eq('plan_id', id);
    }
  }
  Future<void> deactivatePlan(String id) async { await _c.from('membership_plans').update({'is_active':false}).eq('plan_id', id); }

  Future<List<Map<String,dynamic>>> getSubscriptions() async {
    final data = await _c.from('subscriptions').select('*, users:member_id(full_name,email)').order('requested_at', ascending:false);
    return (data as List).map((e)=>Map<String,dynamic>.from(e)).toList();
  }
  Future<List<Map<String,dynamic>>> getPayments({String? status}) async {
    var q = _c.from('payments').select('*, subscriptions(plan_name_snapshot, member_id, users:member_id(full_name,email))');
    if (status!=null) {
      q = q.eq('status', status);
    }
    final data = await q.order('created_at', ascending:false);
    return (data as List).map((e)=>Map<String,dynamic>.from(e)).toList();
  }
  Future<void> finalizePayment({required String paymentId, required String decision}) async {
    try {
      await _c.rpc('admin_finalize_payment', params: {'p_payment_id': paymentId, 'p_decision': decision});
    } on PostgrestException catch (e) { throw AppException(e.message, code:e.code); }
  }
  Future<void> upsertSchedule({String? id, required int dayOfWeek, String? opensAt, String? closesAt, required bool isClosed, String? effectiveFrom, String? effectiveTo}) async {
    final payload = {'day_of_week':dayOfWeek,'opens_at':opensAt,'closes_at':closesAt,'is_closed':isClosed,'effective_from':effectiveFrom,'effective_to':effectiveTo};
    if (id==null) {
      await _c.from('gym_schedule').insert(payload);
    } else {
      await _c.from('gym_schedule').update(payload).eq('schedule_id', id);
    }
  }
}
