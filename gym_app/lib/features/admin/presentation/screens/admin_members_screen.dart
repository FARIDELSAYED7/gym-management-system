import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/admin_repository.dart';

class AdminMembersScreen extends StatefulWidget { const AdminMembersScreen({super.key}); @override State<AdminMembersScreen> createState()=>_AdminMembersScreenState(); }
class _AdminMembersScreenState extends State<AdminMembersScreen> {
  late Future<List<AdminUserRow>> _future; String _q='';
  @override void initState(){ super.initState(); _future=context.read<AdminRepository>().getMembers(); }
  void _reload()=>setState(()=>_future=context.read<AdminRepository>().getMembers());
  @override Widget build(BuildContext context){
    return RoleShell(title:'Members', currentRoute:'/admin/members',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      body: FutureBuilder<List<AdminUserRow>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load members',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
        final items=(s.data??[]).where((m)=>m.fullName.toLowerCase().contains(_q.toLowerCase())||m.email.toLowerCase().contains(_q.toLowerCase())).toList();
        return Column(children:[
          Padding(padding: const EdgeInsets.fromLTRB(16,16,16,0), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText:'Search members'), onChanged:(v)=>setState(()=>_q=v))),
          Expanded(child: items.isEmpty? const FeedbackStateView(icon:Icons.people_outline,title:'No members found',message:'No member accounts match.'):
            ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final m=items[i]; return AppCard(child: ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(child: Icon(Icons.person_outline)), title: Text(m.fullName), subtitle: Text(m.email), trailing: PopupMenuButton<String>(onSelected:(v) async { await context.read<AdminRepository>().setUserStatus(m.id, v=='deactivate'?'inactive':'active'); _reload(); }, itemBuilder:(_)=>[PopupMenuItem(value: m.status=='active'?'deactivate':'activate', child: Text(m.status=='active'?'Deactivate':'Activate'))]))); }))
        ]);
      }));
  }
}
