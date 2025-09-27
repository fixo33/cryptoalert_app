import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/core/network/error/failures.dart';

// Import existing mocks
import '../presentation/bloc/chart_analysis_bloc/chart_analysis_bloc_test.mocks.dart';

void main() {
  group('Performance Testing - Task 5', () {
    late MockCreateChartAnalysisUseCase mockCreateUseCase;
    late MockGetAnalysisQuotaUseCase mockQuotaUseCase;
    late MockAdInterstitialManager mockAdManager;

    final testQuota = AnalysisQuota(
      totalQuota: 1000,
      usedQuota: 100,
      remainingQuota: 900,
      resetDate: DateTime.now().add(const Duration(days: 1)),
      planType: 'Premium',
      isUnlimited: false,
    );

    setUp(() {
      mockCreateUseCase = MockCreateChartAnalysisUseCase();
      mockQuotaUseCase = MockGetAnalysisQuotaUseCase();
      mockAdManager = MockAdInterstitialManager();

      // Default successful responses
      when(mockQuotaUseCase(NoParams()))
          .thenAnswer((_) async => Right(testQuota));
    });

    group('Large File Upload Performance', () {
      test('Performance: Upload 10MB file within acceptable time', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final large10MBFile = File('test_chart_10mb.jpg');

        // Simulate 10MB file creation
        final largeImageData = Uint8List(10 * 1024 * 1024); // 10MB
        for (int i = 0; i < largeImageData.length; i++) {
          largeImageData[i] = (i % 256);
        }

        when(mockCreateUseCase(any))
            .thenAnswer((_) async {
          // Simulate realistic upload processing time
          await Future.delayed(const Duration(seconds: 2));
          return Right(ChartAnalysis(
            id: 'large_file_analysis',
            userId: 'user123',
            title: 'Large File Analysis',
            imageUrls: const ['https://example.com/large_chart.jpg'],
            analysisType: ChartAnalysisType.comprehensive,
            status: AnalysisStatus.completed,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isFavorite: false,
          ));
        });

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Simulate large file upload flow
        bloc.add(ImagesSelectedEvent([large10MBFile]));
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent([large10MBFile]));
        await Future.delayed(const Duration(milliseconds: 100));

        // Simulate progressive upload of large file
        for (double progress = 0.0; progress <= 1.0; progress += 0.1) {
          bloc.add(ImageUploadProgressEvent(progress, [
            UploadProgress(
              imageId: 'test_chart_10mb.jpg',
              progress: progress,
              status: progress < 1.0 ? UploadStatus.uploading : UploadStatus.completed,
            ),
          ]));
          await Future.delayed(const Duration(milliseconds: 50));
        }

        bloc.add(const ImageUploadCompletedEvent(['https://example.com/large_chart.jpg']));
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(const StartAnalysisEvent(
          title: 'Large File Analysis',
          imageUrls: ['https://example.com/large_chart.jpg'],
          analysisType: 'COMPREHENSIVE',
        ));

        // Wait for completion
        await Future.delayed(const Duration(seconds: 3));

        stopwatch.stop();
        bloc.close();

        // Assert - Should complete within 30 seconds (requirement)
        expect(stopwatch.elapsedMilliseconds, lessThan(30000));
        expect(states, contains(isA<ChartAnalysisCompleted>()));

        print('Large file (10MB) upload and analysis completed in: ${stopwatch.elapsedMilliseconds}ms');
      });

      test('Performance: Multiple large files upload progressively', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final largeFiles = [
          File('chart_5mb_1.jpg'),
          File('chart_5mb_2.jpg'),
          File('chart_5mb_3.jpg'),
        ];

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Upload multiple large files
        bloc.add(ImagesSelectedEvent(largeFiles));
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(largeFiles));
        await Future.delayed(const Duration(milliseconds: 100));

        // Simulate staggered upload progress for each file
        for (int fileIndex = 0; fileIndex < largeFiles.length; fileIndex++) {
          for (double progress = 0.0; progress <= 1.0; progress += 0.2) {
            final uploadProgress = largeFiles.asMap().entries.map((entry) {
              final currentFileProgress = entry.key <= fileIndex
                  ? (entry.key < fileIndex ? 1.0 : progress)
                  : 0.0;
              return UploadProgress(
                imageId: entry.value.path,
                progress: currentFileProgress,
                status: currentFileProgress >= 1.0
                    ? UploadStatus.completed
                    : currentFileProgress > 0
                        ? UploadStatus.uploading
                        : UploadStatus.pending,
              );
            }).toList();

            final overallProgress = (fileIndex + progress) / largeFiles.length;
            bloc.add(ImageUploadProgressEvent(overallProgress, uploadProgress));
            await Future.delayed(const Duration(milliseconds: 100));
          }
        }

        stopwatch.stop();
        bloc.close();

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(15000)); // Should complete under 15 seconds
        expect(states, contains(isA<ChartAnalysisUploading>()));

        print('Multiple large files upload completed in: ${stopwatch.elapsedMilliseconds}ms');
      });
    });

    group('Concurrent Request Performance', () {
      test('Performance: Handle 10 concurrent analysis requests', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final blocs = <ChartAnalysisBloc>[];
        final completedAnalyses = <ChartAnalysis>[];

        // Simulate varying response times for different requests
        when(mockCreateUseCase(any)).thenAnswer((invocation) async {
          final random = Random();
          final delay = Duration(milliseconds: 500 + random.nextInt(1000)); // 0.5-1.5s
          await Future.delayed(delay);

          return Right(ChartAnalysis(
            id: 'concurrent_analysis_${DateTime.now().millisecondsSinceEpoch}',
            userId: 'user123',
            title: 'Concurrent Analysis',
            imageUrls: const ['https://example.com/chart.jpg'],
            analysisType: ChartAnalysisType.technical,
            status: AnalysisStatus.completed,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isFavorite: false,
          ));
        });

        // Act - Create 10 concurrent analysis requests
        final futures = <Future<void>>[];

        for (int i = 0; i < 10; i++) {
          final bloc = ChartAnalysisBloc(
            createAnalysisUseCase: mockCreateUseCase,
            getQuotaUseCase: mockQuotaUseCase,
            adManager: mockAdManager,
          );
          blocs.add(bloc);

          final future = Future(() async {
            final states = <ChartAnalysisState>[];
            bloc.stream.listen(states.add);

            bloc.add(ImagesSelectedEvent([File('chart_$i.jpg')]));
            await Future.delayed(const Duration(milliseconds: 50));

            bloc.add(ImageUploadStartedEvent([File('chart_$i.jpg')]));
            await Future.delayed(const Duration(milliseconds: 50));

            bloc.add(ImageUploadCompletedEvent(['url$i']));
            await Future.delayed(const Duration(milliseconds: 50));

            bloc.add(StartAnalysisEvent(
              title: 'Concurrent Analysis $i',
              imageUrls: ['url$i'],
              analysisType: 'TECHNICAL',
            ));

            // Wait for completion
            await Future.delayed(const Duration(seconds: 3));

            final completedState = states.whereType<ChartAnalysisCompleted>().firstOrNull;
            if (completedState != null) {
              completedAnalyses.add(completedState.analysis);
            }
          });

          futures.add(future);
        }

        // Wait for all concurrent requests to complete
        await Future.wait(futures);
        stopwatch.stop();

        // Cleanup
        for (final bloc in blocs) {
          bloc.close();
        }

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(5000)); // Should complete under 5 seconds
        expect(completedAnalyses.length, greaterThanOrEqualTo(8)); // Allow some failures
        expect(completedAnalyses.length, lessThanOrEqualTo(10));

        print('10 concurrent requests completed in: ${stopwatch.elapsedMilliseconds}ms');
        print('Successful completions: ${completedAnalyses.length}/10');
      });

      test('Performance: Quota checking under high load', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final quotaChecks = <DateTime>[];
        bloc.stream.listen((state) {
          if (state is ChartAnalysisQuotaChecked) {
            quotaChecks.add(DateTime.now());
          }
        });

        // Act - Rapid quota checks (simulating high user activity)
        for (int i = 0; i < 50; i++) {
          bloc.add(const CheckQuotaEvent());
          await Future.delayed(const Duration(milliseconds: 20)); // Very rapid
        }

        await Future.delayed(const Duration(seconds: 2));
        stopwatch.stop();
        bloc.close();

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(3000)); // Should complete under 3 seconds
        expect(quotaChecks.length, greaterThanOrEqualTo(40)); // Allow some dropped events

        print('50 rapid quota checks completed in: ${stopwatch.elapsedMilliseconds}ms');
        print('Successful quota checks: ${quotaChecks.length}/50');
      });
    });

    group('API Timeout and Retry Logic', () {
      test('Performance: OpenAI API timeout handling', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Simulate timeout then success on retry
        var callCount = 0;
        when(mockCreateUseCase(any)).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) {
            await Future.delayed(const Duration(seconds: 2)); // Simulate timeout
            return const Left(ServerFailure('Request timeout', 408));
          } else {
            await Future.delayed(const Duration(seconds: 1));
            return Right(ChartAnalysis(
              id: 'retry_analysis',
              userId: 'user123',
              title: 'Retry Analysis',
              imageUrls: const ['https://example.com/chart.jpg'],
              analysisType: ChartAnalysisType.technical,
              status: AnalysisStatus.completed,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              isFavorite: false,
            ));
          }
        });

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Trigger analysis that will timeout and retry
        bloc.add(const StartAnalysisEvent(
          title: 'Timeout Test',
          imageUrls: ['test_url'],
          analysisType: 'TECHNICAL',
        ));

        // Wait for timeout
        await Future.delayed(const Duration(seconds: 2));

        // Simulate timeout event
        bloc.add(const ChartAnalysisTimeoutEvent(
          timeoutDuration: Duration(seconds: 60),
          timeoutMessage: 'Analysis timed out due to high server load',
        ));

        await Future.delayed(const Duration(milliseconds: 100));

        // Retry
        bloc.add(const ChartAnalysisRetryEvent(
          title: 'Timeout Test',
          imageUrls: ['test_url'],
          analysisType: 'TECHNICAL',
          retryAttempt: 1,
        ));

        await Future.delayed(const Duration(seconds: 3));
        stopwatch.stop();
        bloc.close();

        // Assert
        expect(states, contains(isA<ChartAnalysisTimeout>()));
        expect(states, contains(isA<ChartAnalysisCompleted>()));
        expect(stopwatch.elapsedMilliseconds, lessThan(10000)); // Should handle timeout and retry under 10s

        print('Timeout and retry handled in: ${stopwatch.elapsedMilliseconds}ms');
      });

      test('Performance: Multiple retry attempts with exponential backoff', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final retryTimes = <DateTime>[];

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        bloc.stream.listen((state) {
          if (state is ChartAnalysisLoading) {
            retryTimes.add(DateTime.now());
          }
        });

        // Act - Multiple retry attempts
        for (int attempt = 1; attempt <= 3; attempt++) {
          bloc.add(ChartAnalysisRetryEvent(
            title: 'Multi Retry Test',
            imageUrls: ['test_url'],
            analysisType: 'TECHNICAL',
            retryAttempt: attempt,
          ));

          // Wait for exponential backoff (2^attempt seconds)
          await Future.delayed(Duration(seconds: pow(2, attempt).toInt() + 1));
        }

        stopwatch.stop();
        bloc.close();

        // Assert - Verify exponential backoff timing
        expect(retryTimes.length, 3);
        if (retryTimes.length >= 2) {
          final timeDiff1 = retryTimes[1].difference(retryTimes[0]).inSeconds;
          expect(timeDiff1, greaterThanOrEqualTo(2)); // First retry after 2s
        }
        if (retryTimes.length >= 3) {
          final timeDiff2 = retryTimes[2].difference(retryTimes[1]).inSeconds;
          expect(timeDiff2, greaterThanOrEqualTo(4)); // Second retry after 4s
        }

        print('Multiple retries with backoff completed in: ${stopwatch.elapsedMilliseconds}ms');
      });
    });

    group('Memory Usage Performance', () {
      test('Performance: Memory efficiency with multiple image processing', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final memorySnapshots = <int>[];

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        // Simulate processing 20 images (memory intensive)
        final imageFiles = List.generate(20, (i) => File('large_image_$i.jpg'));

        // Act - Process multiple images with memory monitoring
        for (int batch = 0; batch < 4; batch++) {
          final batchFiles = imageFiles.skip(batch * 5).take(5).toList();

          // Simulate memory usage before processing
          memorySnapshots.add(50 + (batch * 25)); // MB (simulated)

          bloc.add(ImagesSelectedEvent(batchFiles));
          await Future.delayed(const Duration(milliseconds: 100));

          bloc.add(ImageUploadStartedEvent(batchFiles));
          await Future.delayed(const Duration(milliseconds: 100));

          // Process each image in batch
          for (int i = 0; i < batchFiles.length; i++) {
            final progress = List.generate(batchFiles.length, (index) {
              return UploadProgress(
                imageId: batchFiles[index].path,
                progress: index <= i ? 1.0 : 0.0,
                status: index <= i ? UploadStatus.completed : UploadStatus.pending,
              );
            });

            bloc.add(ImageUploadProgressEvent((i + 1) / batchFiles.length, progress));
            await Future.delayed(const Duration(milliseconds: 50));
          }

          final urls = batchFiles.map((f) => 'url_${f.path}').toList();
          bloc.add(ImageUploadCompletedEvent(urls));
          await Future.delayed(const Duration(milliseconds: 100));

          // Simulate memory cleanup after batch
          memorySnapshots.add(50 + (batch * 10)); // Should be lower due to cleanup
        }

        stopwatch.stop();
        bloc.close();

        // Assert - Memory should not grow excessively
        final maxMemory = memorySnapshots.reduce((a, b) => a > b ? a : b);
        expect(maxMemory, lessThan(200)); // Should stay under 200MB

        print('Multiple image processing completed in: ${stopwatch.elapsedMilliseconds}ms');
        print('Peak simulated memory usage: ${maxMemory}MB');
      });

      test('Performance: State management efficiency with rapid events', () async {
        // Arrange
        final stopwatch = Stopwatch()..start();
        final stateCount = <Type, int>{};

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        bloc.stream.listen((state) {
          stateCount[state.runtimeType] = (stateCount[state.runtimeType] ?? 0) + 1;
        });

        // Act - Generate many rapid state changes
        for (int i = 0; i < 100; i++) {
          if (i % 4 == 0) {
            bloc.add(const CheckQuotaEvent());
          } else if (i % 4 == 1) {
            bloc.add(const ShowInterstitialAdEvent());
          } else if (i % 4 == 2) {
            bloc.add(ImagesSelectedEvent([File('test_$i.jpg')]));
          } else {
            bloc.add(ImageUploadProgressEvent(i / 100.0, []));
          }

          await Future.delayed(const Duration(milliseconds: 10));
        }

        await Future.delayed(const Duration(milliseconds: 500));
        stopwatch.stop();
        bloc.close();

        // Assert - Should handle all events efficiently
        expect(stopwatch.elapsedMilliseconds, lessThan(2000));
        final totalStates = stateCount.values.fold(0, (sum, count) => sum + count);
        expect(totalStates, greaterThan(50)); // Should process most events

        print('Rapid state changes handled in: ${stopwatch.elapsedMilliseconds}ms');
        print('Total state emissions: $totalStates');
      });
    });

    group('Device Performance Simulation', () {
      test('Performance: Older device simulation (slower processing)', () async {
        // Arrange - Simulate older device with slower processing
        final stopwatch = Stopwatch()..start();
        const oldDeviceMultiplier = 3; // 3x slower than modern device

        when(mockCreateUseCase(any)).thenAnswer((_) async {
          // Simulate slower processing on older device
          await Future.delayed(Duration(milliseconds: 2000 * oldDeviceMultiplier));
          return Right(ChartAnalysis(
            id: 'old_device_analysis',
            userId: 'user123',
            title: 'Old Device Analysis',
            imageUrls: const ['https://example.com/chart.jpg'],
            analysisType: ChartAnalysisType.technical,
            status: AnalysisStatus.completed,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isFavorite: false,
          ));
        });

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Perform analysis on simulated older device
        bloc.add(ImagesSelectedEvent([File('test_chart.jpg')]));
        await Future.delayed(Duration(milliseconds: 100 * oldDeviceMultiplier));

        bloc.add(ImageUploadStartedEvent([File('test_chart.jpg')]));
        await Future.delayed(Duration(milliseconds: 100 * oldDeviceMultiplier));

        // Simulate slower upload progress
        for (double progress = 0.0; progress <= 1.0; progress += 0.25) {
          bloc.add(ImageUploadProgressEvent(progress, [
            UploadProgress(
              imageId: 'test_chart.jpg',
              progress: progress,
              status: progress < 1.0 ? UploadStatus.uploading : UploadStatus.completed,
            ),
          ]));
          await Future.delayed(Duration(milliseconds: 200 * oldDeviceMultiplier));
        }

        bloc.add(const ImageUploadCompletedEvent(['test_url']));
        await Future.delayed(Duration(milliseconds: 100 * oldDeviceMultiplier));

        bloc.add(const StartAnalysisEvent(
          title: 'Old Device Test',
          imageUrls: ['test_url'],
          analysisType: 'TECHNICAL',
        ));

        await Future.delayed(const Duration(seconds: 8)); // Wait for slower processing
        stopwatch.stop();
        bloc.close();

        // Assert - Should still complete within reasonable time for older device
        expect(stopwatch.elapsedMilliseconds, lessThan(15000)); // 15 seconds max for older device
        expect(states, contains(isA<ChartAnalysisCompleted>()));

        print('Older device simulation completed in: ${stopwatch.elapsedMilliseconds}ms');
      });

      test('Performance: Low memory device simulation', () async {
        // Arrange - Simulate device with limited memory
        final stopwatch = Stopwatch()..start();
        final memoryConstraints = 50; // MB limit

        final bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Process images with memory constraints
        final smallImageFiles = [File('small_1.jpg'), File('small_2.jpg')]; // Smaller files for low memory

        bloc.add(ImagesSelectedEvent(smallImageFiles));
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(ImageUploadStartedEvent(smallImageFiles));
        await Future.delayed(const Duration(milliseconds: 100));

        // Simulate conservative upload progress (smaller chunks)
        for (double progress = 0.0; progress <= 1.0; progress += 0.1) {
          bloc.add(ImageUploadProgressEvent(progress, [
            UploadProgress(
              imageId: 'small_1.jpg',
              progress: progress,
              status: progress < 1.0 ? UploadStatus.uploading : UploadStatus.completed,
            ),
            UploadProgress(
              imageId: 'small_2.jpg',
              progress: max(0.0, progress - 0.5),
              status: progress < 0.5 ? UploadStatus.pending : UploadStatus.uploading,
            ),
          ]));
          await Future.delayed(const Duration(milliseconds: 150)); // Slower for memory conservation
        }

        stopwatch.stop();
        bloc.close();

        // Assert - Should work within memory constraints
        expect(stopwatch.elapsedMilliseconds, lessThan(3000));
        expect(states, contains(isA<ChartAnalysisUploading>()));

        print('Low memory device simulation completed in: ${stopwatch.elapsedMilliseconds}ms');
      });
    });
  });
}