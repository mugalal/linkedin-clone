import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/notifications/notification_helper.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_bloc.dart'
    as jobs_bloc;
import 'package:project/jobs_hiring/presentation/blocs/job_details/job_details_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/job_application/job_application_bloc.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/provider/comProf_provider.dart' as profile;
import 'package:project/core/constants/colors.dart';
import 'package:app_links/app_links.dart';
import 'package:project/jobs_hiring/data/repositories/job_repository.dart';
import 'package:project/jobs_hiring/data/datasoucres/remote/job_remote_datasource.dart';
import 'package:project/jobs_hiring/data/repositories/application_repository.dart';
import 'package:project/jobs_hiring/data/datasoucres/remote/application_remote_datasource.dart';
import 'package:project/jobs_hiring/presentation/blocs/application_status/application_status_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/saved_jobs/saved_jobs_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:project/config/app_config.dart';

// Providers
final applicationRemoteDataSourceProvider =
    Provider<ApplicationRemoteDataSource>((ref) {
      return ApplicationRemoteDataSource();
    });

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  final remoteDataSource = ref.read(applicationRemoteDataSourceProvider);
  return ApplicationRepositoryImpl(remoteDataSource);
});

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final remoteDataSource = JobRemoteDataSource();
  final applicationRepository = ref.read(applicationRepositoryProvider);
  return JobRepositoryImpl(remoteDataSource, applicationRepository);
});

// JobDetailsBloc provider (family provider since it needs jobId)
final jobDetailsBlocProvider = Provider.family<JobDetailsBloc, String>((
  ref,
  jobId,
) {
  final jobRepository = ref.read(jobRepositoryProvider);
  final applicationRepository = ref.read(applicationRepositoryProvider);
  return JobDetailsBloc(jobRepository, applicationRepository);
});

// AllJobsBloc provider
final allJobsBlocProvider = Provider<jobs_bloc.AllJobsBloc>((ref) {
  final repository = ref.read(jobRepositoryProvider);
  return jobs_bloc.AllJobsBloc(repository);
});

// JobApplicationsBloc provider
final jobApplicationsBlocProvider = Provider<JobApplicationsBloc>((ref) {
  final applicationRepository = ref.read(applicationRepositoryProvider);
  return JobApplicationsBloc(applicationRepository);
});

// ApplicationStatusBloc provider (family provider since it needs jobId)
final applicationStatusBlocProvider =
    Provider.family<ApplicationStatusBloc, String>((ref, jobId) {
      final applicationRepository = ref.read(applicationRepositoryProvider);
      return ApplicationStatusBloc(applicationRepository);
    });

// SavedJobsBloc provider
final savedJobsBlocProvider = Provider<SavedJobsBloc>((ref) {
  final jobRepository = ref.read(jobRepositoryProvider);
  return SavedJobsBloc(jobRepository);
});
Future<void> _initStripe() async {
  final publishableKey = AppConfig.stripePublishableKey;
  if (publishableKey == null) return;
  Stripe.publishableKey = publishableKey;
  await Stripe.instance.applySettings();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env", isOptional: true);
  await NotificationHelper.instance.init();
  await NotificationHelper.instance.handlePermission();
  await _initStripe();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final logger = Logger();
  final appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAppLinks();
      _loadUserProfile();
    });
  }

  Future<void> _initAppLinks() async {
    final uri = await appLinks.getInitialAppLink();
    if (uri != null) {
      _handleDeepLink(uri);
    }

    appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null && mounted) {
        _handleDeepLink(uri);
      }
    });
  }

  void _handleDeepLink(Uri uri) {
    if (uri.path.contains('reset-password')) {
      final token = uri.queryParameters['token'];
      if (token != null && mounted) {
        Navigator.of(
          context,
        ).pushNamed(AppRoutes.resetPassword, arguments: {'token': token});
      }
    }
  }

  Future<void> _loadUserProfile() async {
    final currentUserId = ref.read(auth.userIdProvider);
    final authState = ref.read(auth.authProvider);

    logger.i('MyApp: Current user ID: $currentUserId');
    logger.i(
      'MyApp: authProvider user: ${authState.user?.toString() ?? 'null'}',
    );

    if (currentUserId == null || !authState.isAuthenticated) {
      logger.w('MyApp: No logged-in user. Skipping profile load.');
      return;
    }

    final token = await userSessionService.token;
    if (token == null || token.isEmpty) {
      logger.w('MyApp: No valid token found for user: $currentUserId');
      return;
    }

    logger.i('MyApp: Loading profile for user: $currentUserId');
    try {
      await ref
          .read(profile.comProfileProvider.notifier)
          .loadProfile(currentUserId, token);
      logger.i(
        'MyApp: Successfully loaded company profile for user: $currentUserId',
      );
    } catch (e) {
      logger.e(
        'MyApp: Failed to load company profile for user: $currentUserId, error: $e',
      );
    }

    if (authState.user == null || !authState.user!.isLoggedIn) {
      logger.w('MyApp: No logged-in user found.');
    } else {
      final loggedInUser = authState.user!;
      logger.i('MyApp: Logged-in user: ${loggedInUser.email}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LinkedIn Clone',
      theme: ThemeData(
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.textPrimary),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20),
        ),
      ),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      onGenerateRoute: (settings) {
        logger.i('MyApp: Navigating to route: ${settings.name}');
        return null;
      },
      onGenerateInitialRoutes: (initialRoute) {
        logger.i('MyApp: Initial route requested: $initialRoute');
        return [
          MaterialPageRoute(
            builder: (context) => AppRoutes.routes[AppRoutes.splash]!(context),
            settings: const RouteSettings(name: AppRoutes.splash),
          ),
        ];
      },
    );
  }
}
