import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/admin_repository.dart';

class AdminTrainersScreen extends StatefulWidget { const AdminTrainersScreen({super.key}); @override State<AdminTrainersScreen> createState()=>_AdminTrainersScreenState(); }
class _AdminTrainersScreenState extends State<AdminTrainersScreen> {
  late Future<List<AdminUserRow>> _future;
  @override void initState(){ super.initState(); _future=context.read<AdminRepository>().getTrainers(); }
  void _reload()=>setState(()=>_future=context.read<AdminRepository>().getTrainers());
  @override Widget build(BuildContext context){
    return RoleShell(title:'Trainers', currentRoute:'/admin/trainers',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      body: FutureBuilder<List<AdminUserRow>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load trainers',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
        final items=s.data??[]; if (items.isEmpty) return const FeedbackStateView(icon:Icons.fitness_center_outlined,title:'No trainers found',message:'Trainer accounts are provisioned by admin (backend/Edge Function).');
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final t=items[i]; return AppCard(child: ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(child: Icon(Icons.fitness_center)), title: Text(t.fullName), subtitle: Text(t.email), trailing: PopupMenuButton<String>(onSelected:(v) async { await context.read<AdminRepository>().setUserStatus(t.id, v=='deactivate'?'inactive':'active'); _reload(); }, itemBuilder:(_)=>[PopupMenuItem(value: t.status=='active'?'deactivate':'activate', child: Text(t.status=='active'?'Deactivate':'Activate'))]))); });
      }));
  }
}
