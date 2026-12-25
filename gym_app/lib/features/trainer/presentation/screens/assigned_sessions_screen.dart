import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/trainer_repository.dart';
import '../../../booking/data/booking_repository.dart';

class AssignedSessionsScreen extends StatefulWidget { const AssignedSessionsScreen({super.key}); @override State<AssignedSessionsScreen> createState()=>_AssignedSessionsScreenState(); }
class _AssignedSessionsScreenState extends State<AssignedSessionsScreen> {
  late Future<List<SessionBooking>> _future;
  @override void initState(){ super.initState(); _future=context.read<TrainerRepository>().getAssignedSessions(); }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Assigned Sessions', currentRoute:'/trainer/sessions',
      items: const [NavItem('Home',Icons.home_outlined,'/trainer/home'), NavItem('Sessions',Icons.calendar_month_outlined,'/trainer/sessions'), NavItem('Availability',Icons.schedule_outlined,'/trainer/availability'), NavItem('Profile',Icons.person_outline,'/trainer/profile')],
      body: FutureBuilder<List<SessionBooking>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load sessions',message:s.error.toString(),actionLabel:'Retry',onAction:()=>setState(()=>_future=context.read<TrainerRepository>().getAssignedSessions()));
        final items=s.data??[]; if (items.isEmpty) return const FeedbackStateView(icon:Icons.event_busy_outlined,title:'No assigned sessions',message:'When members book with you, sessions will appear here.');
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final it=items[i]; return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text(it.memberName ?? 'Member', style: const TextStyle(fontWeight: FontWeight.w700,fontSize:16))), StatusBadge(it.status)]),
          const SizedBox(height:6), Text(Formatters.dateTime(it.startAt)), Text('Ends ${Formatters.time(it.endAt)}', style: const TextStyle(color: Color(0xFF748078))),
        ])); });
      }));
  }
}
