import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/trainer_repository.dart';
import '../../../booking/data/booking_repository.dart';

class AvailabilityScreen extends StatefulWidget { const AvailabilityScreen({super.key}); @override State<AvailabilityScreen> createState()=>_AvailabilityScreenState(); }
class _AvailabilityScreenState extends State<AvailabilityScreen> {
  late Future<List<AvailabilitySlot>> _future;
  @override void initState(){ super.initState(); _future=context.read<TrainerRepository>().getMyAvailability(); }
  Future<void> _reload() async { setState(()=>_future=context.read<TrainerRepository>().getMyAvailability()); }
  Future<void> _add() async {
    final now=DateTime.now();
    final date = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days:365)), initialDate: now);
    if (date==null || !mounted) return;
    final startT = await showTimePicker(context: context, initialTime: const TimeOfDay(hour:9,minute:0));
    if (startT==null || !mounted) return;
    final endT = await showTimePicker(context: context, initialTime: TimeOfDay(hour:(startT.hour+1)%24, minute:startT.minute));
    if (endT==null || !mounted) return;
    final start = DateTime(date.year,date.month,date.day,startT.hour,startT.minute);
    final end = DateTime(date.year,date.month,date.day,endT.hour,endT.minute);
    final messenger = ScaffoldMessenger.of(context);
    final repo = context.read<TrainerRepository>();
    try {
      await repo.addAvailability(startAt:start,endAt:end);
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Availability saved.')));
      _reload();
    } catch(e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ',''))));
    }
  }
  @override Widget build(BuildContext context){
    return RoleShell(title:'My Availability', currentRoute:'/trainer/availability',
      items: const [NavItem('Home',Icons.home_outlined,'/trainer/home'), NavItem('Sessions',Icons.calendar_month_outlined,'/trainer/sessions'), NavItem('Availability',Icons.schedule_outlined,'/trainer/availability'), NavItem('Profile',Icons.person_outline,'/trainer/profile')],
      floatingActionButton: FloatingActionButton(onPressed:_add, child: const Icon(Icons.add)),
      body: FutureBuilder<List<AvailabilitySlot>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load availability',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
        final items=s.data??[]; if (items.isEmpty) return FeedbackStateView(icon:Icons.event_available_outlined,title:'No availability yet',message:'Add your available windows so members can book.',actionLabel:'Add availability',onAction:_add);
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final a=items[i]; return AppCard(child: Row(children:[
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(Formatters.dayDate(a.startAt), style: const TextStyle(fontWeight: FontWeight.w700)), Text('${Formatters.time(a.startAt)} - ${Formatters.time(a.endAt)}')])),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { final messenger = ScaffoldMessenger.of(context); final repo = context.read<TrainerRepository>(); try { await repo.deleteAvailability(a.id); _reload(); } catch(e){ if(!mounted) return; messenger.showSnackBar(SnackBar(content: Text(e.toString()))); } }),
        ])); });
      }));
  }
}
