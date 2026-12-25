import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/admin_repository.dart';

class AdminSubscriptionsScreen extends StatefulWidget { const AdminSubscriptionsScreen({super.key}); @override State<AdminSubscriptionsScreen> createState()=>_AdminSubscriptionsScreenState(); }
class _AdminSubscriptionsScreenState extends State<AdminSubscriptionsScreen> {
  late Future<List<Map<String,dynamic>>> _future;
  @override void initState(){ super.initState(); _future=context.read<AdminRepository>().getSubscriptions(); }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Subscriptions', currentRoute:'/admin/subscriptions',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      body: FutureBuilder<List<Map<String,dynamic>>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load subscriptions',message:s.error.toString(),actionLabel:'Retry',onAction:()=>setState(()=>_future=context.read<AdminRepository>().getSubscriptions()));
        final items=s.data??[]; if (items.isEmpty) return const FeedbackStateView(icon:Icons.subscriptions_outlined,title:'No subscriptions',message:'No subscription requests yet.');
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final sub=items[i]; final user=sub['users'] as Map?; return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text((user?['full_name'] ?? 'Member').toString(), style: const TextStyle(fontWeight: FontWeight.w700))), StatusBadge((sub['status']??'').toString())]),
          const SizedBox(height:4), Text((sub['plan_name_snapshot'] ?? 'Plan').toString()),
          Text('Requested ${Formatters.date(DateTime.parse(sub['requested_at']))}', style: const TextStyle(color: Color(0xFF748078))),
        ])); });
      }));
  }
}
