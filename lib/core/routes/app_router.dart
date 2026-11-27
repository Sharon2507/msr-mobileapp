import 'package:flutter/material.dart';
import '../../screens/role_selection/role_selection_screen.dart';
import '../../screens/auth/reporter_login_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/registration/basic_info_screen.dart';
import '../../screens/registration/kyc_details_screen.dart';
import '../../screens/registration/upload_documents_screen.dart';
import '../../screens/registration/review_submit_screen.dart';
import '../../screens/registration/registration_success_screen.dart';
import '../../screens/main_shell/main_shell_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/submit_news/submit_news_screen.dart';
import 'route_names.dart';
class AppRouter { static Route<dynamic> onGenerateRoute(RouteSettings s){final Widget page=switch(s.name){RouteNames.role=>const RoleSelectionScreen(),RouteNames.reporterLogin=>const ReporterLoginScreen(),RouteNames.forgot=>const ForgotPasswordScreen(),RouteNames.basicInfo=>const BasicInfoScreen(),RouteNames.kyc=>const KycDetailsScreen(),RouteNames.upload=>const UploadDocumentsScreen(),RouteNames.review=>const ReviewSubmitScreen(),RouteNames.success=>const RegistrationSuccessScreen(),RouteNames.home=>const MainShellScreen(),RouteNames.local=>const MainShellScreen(initialIndex:1),RouteNames.news=>const MainShellScreen(initialIndex:2),RouteNames.reports=>const MainShellScreen(initialIndex:3),RouteNames.profile=>const MainShellScreen(initialIndex:4),RouteNames.notifications=>const NotificationsScreen(),RouteNames.search=>const SearchScreen(),RouteNames.submit=>const SubmitNewsScreen(),_=>const RoleSelectionScreen()};return MaterialPageRoute(builder:(_)=>page,settings:s);} }
