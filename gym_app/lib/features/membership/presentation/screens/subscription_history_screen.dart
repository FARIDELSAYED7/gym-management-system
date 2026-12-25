import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/membership_repository.dart';

class SubscriptionHistoryScreen extends StatefulWidget { const SubscriptionHistoryScreen({super.key}); @override State<SubscriptionHistoryScreen> createState()=>_SubscriptionHistoryScreenState(); }
class _SubscriptionHistoryScreenState extends State<SubscriptionHistoryScreen> {
  late Future<List<Subscription>> _future;
  @override void initState(){ super.initState(); _future=context.read<MembershipRepository>().getMySubscriptions(); }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Subscription History', currentRoute:'/member/subscriptions',
      items: const [NavItem('Home',Icons.home_outlined,'/member/home'), NavItem('Plans',Icons.card_membership_outlined,'/member/plans'), NavItem('Trainers',Icons.fitness_center_outlined,'/member/trainers'), NavItem('Sessions',Icons.calendar_month_outlined,'/member/sessions'), NavItem('Profile',Icons.person_outline,'/member/profile')],
      body: FutureBuilder<List<Subscription>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load subscriptions',message:s.error.toString(),actionLabel:'Retry',onAction:()=>setState(()=>_future=context.read<MembershipRepository>().getMySubscriptions()));
        final items=s.data??[]; if (items.isEmpty) return FeedbackStateView(icon:Icons.inbox_outlined,title:'No subscriptions yet',message:'Your subscription history will appear here.',actionLabel:'Browse plans',onAction:()=>context.go('/member/plans'));
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final sub=items[i]; return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text(sub.planName, style: const TextStyle(fontWeight: FontWeight.w700,fontSize:16))), StatusBadge(sub.status)]),
          const SizedBox(height:6), Text('${Formatters.money(sub.price,sub.currency)} • Requested ${Formatters.date(sub.requestedAt)}'),
          Text(sub.endDate==null ? 'End date: pending' : 'End date: ${Formatters.date(sub.endDate!)}', style: const TextStyle(color: Color(0xFF748078))),
        ])); });
      }));
  }
}
