import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/account_created_screen.dart';
import '../../features/member/presentation/screens/member_home_screen.dart';
import '../../features/membership/presentation/screens/plans_screen.dart';
import '../../features/membership/presentation/screens/plan_detail_screen.dart';
import '../../features/membership/presentation/screens/subscription_status_screen.dart';
import '../../features/membership/presentation/screens/subscription_history_screen.dart';
import '../../features/membership/presentation/screens/payment_history_screen.dart';
import '../../features/booking/presentation/screens/trainers_screen.dart';
import '../../features/booking/presentation/screens/trainer_profile_screen.dart';
import '../../features/booking/presentation/screens/select_session_screen.dart';
import '../../features/booking/presentation/screens/my_sessions_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/schedule/presentation/screens/gym_hours_screen.dart';
import '../../features/trainer/presentation/screens/trainer_home_screen.dart';
import '../../features/trainer/presentation/screens/assigned_sessions_screen.dart';
import '../../features/trainer/presentation/screens/availability_screen.dart';
import '../../features/trainer/presentation/screens/trainer_profile_screen.dart' as trainer;
import '../../features/admin/presentation/screens/admin_home_screen.dart';
import '../../features/admin/presentation/screens/admin_members_screen.dart';
import '../../features/admin/presentation/screens/admin_trainers_screen.dart';
import '../../features/admin/presentation/screens/admin_more_screen.dart';
import '../../features/admin/presentation/screens/admin_plans_screen.dart';
import '../../features/admin/presentation/screens/admin_subscriptions_screen.dart';
import '../../features/admin/presentation/screens/admin_payments_screen.dart';
import '../../features/admin/presentation/screens/admin_schedule_screen.dart';
import '../../shared/models/app_role.dart';

class AppRouter {
  final AuthViewModel auth;
  AppRouter(this.auth);

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.isSignedIn;
      final loc = state.matchedLocation;
      final public = {'/splash','/login','/register','/account-created','/staff-login'};
      if (!loggedIn) {
        return public.contains(loc) ? null : '/splash';
      }
      final role = auth.currentUser!.role;
      if (public.contains(loc)) return _homeFor(role);
      if (loc.startsWith('/member') && role != AppRole.member) return _homeFor(role);
      if (loc.startsWith('/trainer') && role != AppRole.trainer) return _homeFor(role);
      if (loc.startsWith('/admin') && role != AppRole.admin) return _homeFor(role);
      return null;
    },
    routes: [
      GoRoute(path:'/splash', builder:(_,__)=>const SplashScreen()),
      GoRoute(path:'/login', builder:(_,__)=>const LoginScreen()),
      GoRoute(path:'/staff-login', builder:(_,__)=>const LoginScreen(staffMode:true)),
      GoRoute(path:'/register', builder:(_,__)=>const RegisterScreen()),
      GoRoute(path:'/account-created', builder:(_,__)=>const AccountCreatedScreen()),

      // Member
      GoRoute(path:'/member/home', builder:(_,__)=>const MemberHomeScreen()),
      GoRoute(path:'/member/plans', builder:(_,__)=>const PlansScreen()),
      GoRoute(path:'/member/plans/:id', builder:(_,s)=>PlanDetailScreen(planId:s.pathParameters['id']!)),
      GoRoute(path:'/member/subscription', builder:(_,__)=>const SubscriptionStatusScreen()),
      GoRoute(path:'/member/subscriptions', builder:(_,__)=>const SubscriptionHistoryScreen()),
      GoRoute(path:'/member/payments', builder:(_,__)=>const PaymentHistoryScreen()),
      GoRoute(path:'/member/trainers', builder:(_,__)=>const TrainersScreen()),
      GoRoute(path:'/member/trainers/:id', builder:(_,s)=>TrainerProfileScreen(trainerId:s.pathParameters['id']!)),
      GoRoute(path:'/member/book/:trainerId', builder:(_,s)=>SelectSessionScreen(trainerId:s.pathParameters['trainerId']!)),
      GoRoute(path:'/member/sessions', builder:(_,__)=>const MySessionsScreen()),
      GoRoute(path:'/member/profile', builder:(_,__)=>const ProfileScreen()),
      GoRoute(path:'/member/hours', builder:(_,__)=>const GymHoursScreen()),

      // Trainer
      GoRoute(path:'/trainer/home', builder:(_,__)=>const TrainerHomeScreen()),
      GoRoute(path:'/trainer/sessions', builder:(_,__)=>const AssignedSessionsScreen()),
      GoRoute(path:'/trainer/availability', builder:(_,__)=>const AvailabilityScreen()),
      GoRoute(path:'/trainer/profile', builder:(_,__)=>const trainer.TrainerProfileScreen()),
      GoRoute(path:'/trainer/hours', builder:(_,__)=>const GymHoursScreen()),

      // Admin
      GoRoute(path:'/admin/home', builder:(_,__)=>const AdminHomeScreen()),
      GoRoute(path:'/admin/members', builder:(_,__)=>const AdminMembersScreen()),
      GoRoute(path:'/admin/trainers', builder:(_,__)=>const AdminTrainersScreen()),
      GoRoute(path:'/admin/more', builder:(_,__)=>const AdminMoreScreen()),
      GoRoute(path:'/admin/plans', builder:(_,__)=>const AdminPlansScreen()),
      GoRoute(path:'/admin/subscriptions', builder:(_,__)=>const AdminSubscriptionsScreen()),
      GoRoute(path:'/admin/payments', builder:(_,__)=>const AdminPaymentsScreen()),
      GoRoute(path:'/admin/schedule', builder:(_,__)=>const AdminScheduleScreen()),
      GoRoute(path:'/admin/profile', builder:(_,__)=>const ProfileScreen()),
      GoRoute(path:'/admin/hours', builder:(_,__)=>const GymHoursScreen()),
    ],
  );

  static String _homeFor(AppRole role) => switch(role){
    AppRole.member => '/member/home',
    AppRole.trainer => '/trainer/home',
    AppRole.admin => '/admin/home',
  };
}
