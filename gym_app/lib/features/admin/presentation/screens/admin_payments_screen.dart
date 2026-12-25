import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/admin_repository.dart';

class AdminPaymentsScreen extends StatefulWidget { const AdminPaymentsScreen({super.key}); @override State<AdminPaymentsScreen> createState()=>_AdminPaymentsScreenState(); }
class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  late Future<List<Map<String,dynamic>>> _future; String _filter='pending';
  @override void initState(){ super.initState(); _load(); }
  void _load(){ _future=context.read<AdminRepository>().getPayments(status: _filter=='all'?null:_filter); }
  void _reload()=>setState(_load);
  Future<void> _decide(String id, String decision) async {
    final messenger = ScaffoldMessenger.of(context);
    final repo = context.read<AdminRepository>();
    final ok = await showDialog<bool>(context: context, builder:(c)=>AlertDialog(title: Text(decision=='paid'?'Confirm payment':'Mark as failed'), content: Text(decision=='paid'?'Mark this payment as paid and activate the subscription?':'Mark this payment as failed and close the subscription request?'), actions:[TextButton(onPressed: ()=>Navigator.pop(c,false), child: const Text('Cancel')), ElevatedButton(onPressed: ()=>Navigator.pop(c,true), child: Text(decision=='paid'?'Confirm paid':'Mark failed'))]));
    if (ok!=true) return;
    try {
      await repo.finalizePayment(paymentId:id, decision:decision);
      _reload();
    } catch(e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ',''))));
    }
  }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Payments', currentRoute:'/admin/payments',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      body: Column(children:[
        Padding(padding: const EdgeInsets.fromLTRB(16,16,16,0), child: Wrap(spacing:8, children:[for(final f in ['pending','paid','failed','all']) ChoiceChip(label: Text(f[0].toUpperCase()+f.substring(1)), selected:_filter==f, onSelected:(_){ setState((){_filter=f; _load();}); })])),
        Expanded(child: FutureBuilder<List<Map<String,dynamic>>>(future:_future, builder:(c,s){
          if (s.connectionState!=ConnectionState.done) return const LoadingView();
          if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load payments',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
          final items=s.data??[]; if (items.isEmpty) return const FeedbackStateView(icon:Icons.payments_outlined,title:'No payments',message:'No payments match this filter.');
          return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final p=items[i]; final sub=p['subscriptions'] as Map?; final user=sub?['users'] as Map?; final status=(p['status']??'').toString(); return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
            Row(children:[Expanded(child: Text((user?['full_name'] ?? 'Member').toString(), style: const TextStyle(fontWeight: FontWeight.w700))), StatusBadge(status)]),
            const SizedBox(height:4), Text((sub?['plan_name_snapshot'] ?? 'Subscription').toString()),
            Text('${Formatters.money(((p['amount'] as num?)??0).toDouble(), (p['currency_code']??'EGP').toString())} • ${(p['method']??'').toString().replaceAll('_',' ')}'),
            if (status=='pending') Padding(padding: const EdgeInsets.only(top:10), child: Row(children:[Expanded(child: AppButton(label:'Mark paid', onPressed: ()=>_decide(p['payment_id'],'paid'))), const SizedBox(width:8), Expanded(child: AppButton(label:'Mark failed', variant: AppButtonVariant.secondary, onPressed: ()=>_decide(p['payment_id'],'failed')))])),
          ])); });
        }))
      ]));
  }
}
