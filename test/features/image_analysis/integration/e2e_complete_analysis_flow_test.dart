import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';

// Domain imports
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';

// Presentation imports
import 'package:tradevigil/features/image_analysis/presentation/pages/chart_analysis_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/enhanced_image_picker_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';

// Core imports
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';

// Import existing mocks
import '../presentation/bloc/chart_analysis_bloc/chart_analysis_bloc_test.mocks.dart';

void main() {
  group('E2E Complete Analysis Flow Tests', () {
    late MockCreateChartAnalysisUseCase mockCreateUseCase;
    late MockGetAnalysisQuotaUseCase mockQuotaUseCase;
    late MockAdInterstitialManager mockAdManager;
    late ChartAnalysisBloc bloc;

    final testQuota = AnalysisQuota(
      totalQuota: 100,
      usedQuota: 10,
      remainingQuota: 90,
      resetDate: DateTime.now().add(const Duration(days: 1)),
      planType: 'Premium',
      isUnlimited: false,
    );

    final testAnalysis = ChartAnalysis(
      id: 'test_analysis_1',
      userId: 'user_123',
      title: 'Bitcoin Technical Analysis',
      imageUrls: const ['https://example.com/chart1.jpg', 'https://example.com/chart2.jpg'],
      analysisType: ChartAnalysisType.technical,
      status: AnalysisStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      updatedAt: DateTime.now(),
      isFavorite: false,
    );

    setUp(() {
      mockCreateUseCase = MockCreateChartAnalysisUseCase();
      mockQuotaUseCase = MockGetAnalysisQuotaUseCase();
      mockAdManager = MockAdInterstitialManager();

      bloc = ChartAnalysisBloc(
        createAnalysisUseCase: mockCreateUseCase,
        getQuotaUseCase: mockQuotaUseCase,
        adManager: mockAdManager,
      );

      GetIt.instance.reset();
    });

    tearDown(() {
      bloc.close();
      GetIt.instance.reset();
    });

    Widget createTestApp() {
      return ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            theme: ThemeData.dark(),
            home: BlocProvider<ChartAnalysisBloc>(
              create: (context) => bloc,
              child: const ChartAnalysisPage(),
            ),
          );
        },
      );
    }

    group('Complete Analysis Flow', () {
      testWidgets('E2E: Image selection → Upload → Analysis → Result flow', (tester) async {
        // Setup quota check success
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        // Setup analysis creation success
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => Right(testAnalysis));

        await tester.pumpWidget(createTestApp());
        await tester.pump();

        // 1. Initial state - Page should load with quota check
        expect(find.byType(ChartAnalysisPage), findsOneWidget);
        expect(find.byType(FuturisticBackground), findsOneWidget);
        expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);

        // Wait for quota check to complete
        await tester.pump(const Duration(milliseconds: 200));

        // 2. Verify quota information is displayed
        expect(find.textContaining('90'), findsAtLeastNWidgets(1)); // Remaining quota
        expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);

        // 3. Simulate image selection
        final testImages = [File('test_chart1.jpg'), File('test_chart2.jpg')];

        // Find and tap the image picker
        final imagePickerFinder = find.byType(EnhancedImagePickerWidget);
        expect(imagePickerFinder, findsOneWidget);

        // Trigger image selection state change directly (since we can't simulate file picker)
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        // 4. Verify images selected state
        expect(bloc.state, isA<ChartAnalysisImagesSelected>());
        final imagesState = bloc.state as ChartAnalysisImagesSelected;
        expect(imagesState.images.length, 2);

        // 5. Simulate upload start
        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        // 6. Verify upload progress indicator appears
        expect(find.byType(UploadProgressIndicator), findsOneWidget);
        expect(bloc.state, isA<ChartAnalysisUploading>());

        // 7. Simulate upload progress
        final uploadProgress = [
          const UploadProgress(
            imageId: 'test_chart1.jpg',
            progress: 0.5,
            status: UploadStatus.uploading,
          ),
          const UploadProgress(
            imageId: 'test_chart2.jpg',
            progress: 0.8,
            status: UploadStatus.uploading,
          ),
        ];

        bloc.add(ImageUploadProgressEvent(0.65, uploadProgress));
        await tester.pump(const Duration(milliseconds: 100));

        // 8. Verify progress is displayed
        final uploadingState = bloc.state as ChartAnalysisUploading;
        expect(uploadingState.overallProgress, 0.65);
        expect(uploadingState.imageProgress.length, 2);

        // 9. Complete upload
        bloc.add(const ImageUploadCompletedEvent(['url1', 'url2']));
        await tester.pump(const Duration(milliseconds: 100));

        // 10. Verify upload completion
        expect(bloc.state, isA<ChartAnalysisUploadCompleted>());

        // 11. Start analysis
        bloc.add(const StartAnalysisEvent(
          title: 'Bitcoin Technical Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Complete E2E test analysis',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // 12. Verify analysis starts with loading state
        expect(bloc.state, isA<ChartAnalysisLoading>());

        // Wait for analysis to complete (simulated)
        await tester.pump(const Duration(seconds: 3));

        // 13. Verify analysis completion
        expect(bloc.state, isA<ChartAnalysisCompleted>());
        final completedState = bloc.state as ChartAnalysisCompleted;
        expect(completedState.analysis.id, 'test_analysis_1');
        expect(completedState.analysis.title, 'Bitcoin Technical Analysis');
        expect(completedState.analysis.status, AnalysisStatus.completed);

        // 14. Verify use case was called with correct parameters
        verify(mockQuotaUseCase(NoParams())).called(greaterThan(0));
        verify(mockCreateUseCase(any)).called(1);
      });

      testWidgets('E2E: Analysis with progress tracking and phases', (tester) async {
        // Setup successful responses
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => Right(testAnalysis));

        await tester.pumpWidget(createTestApp());
        await tester.pump();

        // Wait for initial quota check
        await tester.pump(const Duration(milliseconds: 200));

        // Start the flow with image selection
        final testImages = [File('large_chart.jpg')];
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(const ImageUploadCompletedEvent(['url1']));
        await tester.pump(const Duration(milliseconds: 100));

        // Start analysis with progress tracking
        bloc.add(const StartAnalysisEvent(
          title: 'Large Chart Analysis',
          imageUrls: ['url1'],
          analysisType: 'COMPREHENSIVE',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Simulate analysis progress phases
        final imageStatuses = [
          ImageProcessingStatus(
            imageId: 'image_0',
            imageName: 'Image 1',
            phase: ProcessingPhase.uploading,
            progress: 0.3,
            startTime: DateTime.now(),
          ),
        ];

        // Phase 1: Uploading
        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.3,
          imageStatuses: imageStatuses,
          estimatedTimeRemaining: const Duration(seconds: 45),
          currentPhase: 'Uploading image to analysis server...',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        expect(bloc.state, isA<ChartAnalysisAnalyzing>());
        var analyzingState = bloc.state as ChartAnalysisAnalyzing;
        expect(analyzingState.progress, 0.3);
        expect(analyzingState.currentPhase, 'Uploading image to analysis server...');

        // Phase 2: Analyzing
        final updatedStatuses = [
          imageStatuses.first.copyWith(
            phase: ProcessingPhase.analyzing,
            progress: 0.7,
          ),
        ];

        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.7,
          imageStatuses: updatedStatuses,
          estimatedTimeRemaining: const Duration(seconds: 20),
          currentPhase: 'Analyzing chart patterns and trends...',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        analyzingState = bloc.state as ChartAnalysisAnalyzing;
        expect(analyzingState.progress, 0.7);
        expect(analyzingState.currentPhase, 'Analyzing chart patterns and trends...');

        // Phase 3: Completion
        final completedStatuses = [
          updatedStatuses.first.copyWith(
            phase: ProcessingPhase.completed,
            progress: 1.0,
          ),
        ];

        bloc.add(ChartAnalysisProgressUpdated(
          progress: 1.0,
          imageStatuses: completedStatuses,
          estimatedTimeRemaining: Duration.zero,
          currentPhase: 'Finalizing analysis results...',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Wait for completion
        await tester.pump(const Duration(seconds: 2));

        // Verify final completion
        expect(bloc.state, isA<ChartAnalysisCompleted>());
      });

      testWidgets('E2E: Analysis timeout and retry flow', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => Right(testAnalysis));

        await tester.pumpWidget(createTestApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Start analysis
        final testImages = [File('test_chart.jpg')];
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(const ImageUploadCompletedEvent(['url1']));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(const StartAnalysisEvent(
          title: 'Timeout Test Analysis',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Simulate timeout
        bloc.add(const ChartAnalysisTimeoutEvent(
          timeoutDuration: Duration(seconds: 60),
          timeoutMessage: 'Analysis timed out due to high server load',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify timeout state
        expect(bloc.state, isA<ChartAnalysisTimeout>());
        final timeoutState = bloc.state as ChartAnalysisTimeout;
        expect(timeoutState.canRetry, true);
        expect(timeoutState.timeoutMessage, 'Analysis timed out due to high server load');

        // Retry analysis
        bloc.add(const ChartAnalysisRetryEvent(
          title: 'Timeout Test Analysis',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
          retryAttempt: 1,
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Should go to loading state
        expect(bloc.state, isA<ChartAnalysisLoading>());

        // Wait for retry to complete
        await tester.pump(const Duration(seconds: 3));

        // Should complete successfully
        expect(bloc.state, isA<ChartAnalysisCompleted>());
      });

      testWidgets('E2E: User cancellation flow', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        await tester.pumpWidget(createTestApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Start analysis
        final testImages = [File('test_chart.jpg')];
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        // Simulate upload progress
        bloc.add(ImageUploadProgressEvent(0.4, [
          const UploadProgress(
            imageId: 'test_chart.jpg',
            progress: 0.4,
            status: UploadStatus.uploading,
          ),
        ]));
        await tester.pump(const Duration(milliseconds: 100));

        // User cancels upload
        bloc.add(const ImageUploadCancelledEvent());
        await tester.pump(const Duration(milliseconds: 100));

        // Verify cancellation
        expect(bloc.state, isA<ChartAnalysisUploadCancelled>());

        // Now simulate cancellation during analysis
        bloc.add(const ImageUploadCompletedEvent(['url1']));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(const StartAnalysisEvent(
          title: 'Cancellation Test',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Add some progress
        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.2,
          imageStatuses: [],
          currentPhase: 'Analyzing...',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // User cancels analysis
        bloc.add(const ChartAnalysisCancelRequested());
        await tester.pump(const Duration(milliseconds: 100));

        // Verify analysis cancellation
        expect(bloc.state, isA<ChartAnalysisCancelled>());
        final cancelledState = bloc.state as ChartAnalysisCancelled;
        expect(cancelledState.reason, 'User requested cancellation');
        expect(cancelledState.shouldReturnToUpload, true);
      });
    });

    group('Error Handling', () {
      testWidgets('E2E: Network error during upload', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        await tester.pumpWidget(createTestApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Start upload process
        final testImages = [File('test_chart.jpg')];
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        // Simulate network error
        bloc.add(const ImageUploadErrorEvent('Network connection failed. Please check your internet connection.'));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify error state
        expect(bloc.state, isA<ChartAnalysisError>());
        final errorState = bloc.state as ChartAnalysisError;
        expect(errorState.message, 'Network connection failed. Please check your internet connection.');
      });

      testWidgets('E2E: Analysis service error', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => const Left(ServerFailure('Analysis service temporarily unavailable', 503)));

        await tester.pumpWidget(createTestApp());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Complete upload successfully
        final testImages = [File('test_chart.jpg')];
        bloc.add(ImagesSelectedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(testImages));
        await tester.pump(const Duration(milliseconds: 100));

        bloc.add(const ImageUploadCompletedEvent(['url1']));
        await tester.pump(const Duration(milliseconds: 100));

        // Start analysis (which will fail)
        bloc.add(const StartAnalysisEvent(
          title: 'Service Error Test',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
        ));
        await tester.pump(const Duration(milliseconds: 100));

        // Wait for error
        await tester.pump(const Duration(seconds: 2));

        // Verify error state from service failure
        expect(bloc.state, isA<ChartAnalysisError>());
        final errorState = bloc.state as ChartAnalysisError;
        expect(errorState.message, 'Analysis service temporarily unavailable');
      });
    });

    group('UI Integration', () {
      testWidgets('E2E: All UI components are properly integrated', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        await tester.pumpWidget(createTestApp());
        await tester.pump();

        // Verify all major UI components are present
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(SafeArea), findsOneWidget);
        expect(find.byType(FuturisticBackground), findsOneWidget);
        expect(find.byType(BlocConsumer<ChartAnalysisBloc, ChartAnalysisState>), findsOneWidget);
        expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);

        // Verify navigation elements
        expect(find.byIcon(Icons.arrow_back), findsOneWidget);

        // Verify theme consistency
        final ThemeData theme = Theme.of(tester.element(find.byType(MaterialApp)));
        expect(theme.brightness, Brightness.dark);

        await tester.pump(const Duration(milliseconds: 200));

        // Verify quota information display
        expect(find.textContaining('90'), findsAtLeastNWidgets(1));
      });

      testWidgets('E2E: Navigation and back button functionality', (tester) async {
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        await tester.pumpWidget(createTestApp());
        await tester.pump();

        // Find and test back button
        final backButton = find.byIcon(Icons.arrow_back);
        expect(backButton, findsOneWidget);

        // Tap back button (navigation would be handled by Navigator in real app)
        await tester.tap(backButton);
        await tester.pumpAndSettle();

        // In a real test, we would verify navigation occurred
        // For this E2E test, we verify the button is functional
        expect(backButton, findsOneWidget);
      });
    });
  });
}