import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/membership_repository.dart';

class PaymentHistoryScreen extends StatefulWidget { const PaymentHistoryScreen({super.key}); @override State<PaymentHistoryScreen> createState()=>_PaymentHistoryScreenState(); }
class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late Future<List<PaymentRecord>> _future;
  @override void initState(){ super.initState(); _future=context.read<MembershipRepository>().getMyPayments(); }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Payment History', currentRoute:'/member/payments',
      items: const [NavItem('Home',Icons.home_outlined,'/member/home'), NavItem('Plans',Icons.card_membership_outlined,'/member/plans'), NavItem('Trainers',Icons.fitness_center_outlined,'/member/trainers'), NavItem('Sessions',Icons.calendar_month_outlined,'/member/sessions'), NavItem('Profile',Icons.person_outline,'/member/profile')],
      body: FutureBuilder<List<PaymentRecord>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.wifi_off_outlined,title:'Could not load payments',message:s.error.toString(),actionLabel:'Retry',onAction:()=>setState(()=>_future=context.read<MembershipRepository>().getMyPayments()));
        final items=s.data??[]; if (items.isEmpty) return const FeedbackStateView(icon:Icons.receipt_long_outlined,title:'No payments yet',message:'Your payment records will appear here after you request a subscription.');
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final p=items[i]; return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text(p.planName ?? 'Subscription payment', style: const TextStyle(fontWeight: FontWeight.w700,fontSize:16))), StatusBadge(p.status)]),
          const SizedBox(height:6), Text(Formatters.money(p.amount,p.currency)),
          Text('Method: ${p.method.replaceAll('_',' ')}', style: const TextStyle(color: Color(0xFF748078))),
          Text(p.paidAt!=null ? 'Paid: ${Formatters.dateTime(p.paidAt!)}' : 'Created: ${Formatters.dateTime(p.createdAt)}', style: const TextStyle(color: Color(0xFF748078))),
        ])); });
      }));
  }
}
