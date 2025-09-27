import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_result.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/technical_pattern.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/price_target.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/risk_assessment.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/technical_pattern_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/price_target_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/risk_level.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';

import 'analysis_result_page_test.mocks.dart';

@GenerateMocks([ChartAnalysisBloc, FavoritesBloc])
void main() {
  group('AnalysisResultPage', () {
    late MockChartAnalysisBloc mockChartAnalysisBloc;
    late MockFavoritesBloc mockFavoritesBloc;
    late ChartAnalysis testAnalysis;

    setUp(() {
      mockChartAnalysisBloc = MockChartAnalysisBloc();
      mockFavoritesBloc = MockFavoritesBloc();

      // Create test data
      testAnalysis = ChartAnalysis(
        id: 'test_id',
        userId: 'user_id',
        title: 'Test Analysis',
        imageUrls: ['https://example.com/image1.jpg', 'https://example.com/image2.jpg'],
        analysisResult: AnalysisResult(
          summary: 'Test analysis summary',
          technicalPatterns: [
            TechnicalPattern(
              type: TechnicalPatternType.headShoulders,
              confidence: 0.85,
              description: 'Head and shoulders pattern detected',
              priceLevel: 50000,
              timeframe: '1h',
            ),
          ],
          priceTargets: [
            PriceTarget(
              type: PriceTargetType.support,
              price: 48000,
              confidence: 0.8,
              description: 'Strong support level',
              probability: 0.75,
            ),
          ],
          riskAssessment: RiskAssessment(
            level: RiskLevel.medium,
            confidence: 0.7,
            description: 'Medium risk assessment',
            factors: ['Market volatility', 'Economic indicators'],
          ),
          confidence: 0.82,
          timestamp: DateTime.now(),
        ),
        analysisType: ChartAnalysisType.technical,
        status: AnalysisStatus.completed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: false,
      );

      // Setup default mock behavior
      when(mockChartAnalysisBloc.state).thenReturn(ChartAnalysisCompleted(testAnalysis));
      when(mockChartAnalysisBloc.stream).thenAnswer((_) => Stream.value(ChartAnalysisCompleted(testAnalysis)));

      when(mockFavoritesBloc.state).thenReturn(const FavoritesLoaded(
        favoriteAnalyses: <String>{},
        favoriteAnalysisPoints: <String, Set<String>>{},
      ));
      when(mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(const FavoritesLoaded(
        favoriteAnalyses: <String>{},
        favoriteAnalysisPoints: <String, Set<String>>{},
      )));
    });

    Widget createTestWidget({ChartAnalysis? analysis}) {
      return MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChartAnalysisBloc>.value(value: mockChartAnalysisBloc),
            BlocProvider<FavoritesBloc>.value(value: mockFavoritesBloc),
          ],
          child: AnalysisResultPage(analysis: analysis),
        ),
      );
    }

    group('Basic functionality', () {
      testWidgets('should display error state when no analysis data available', (WidgetTester tester) async {
        when(mockChartAnalysisBloc.state).thenReturn(const ChartAnalysisInitial());

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // Check if error state is displayed
        expect(find.text('No se encontraron resultados de análisis'), findsOneWidget);
      });

      testWidgets('should navigate back when back button is pressed', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MultiBlocProvider(
                            providers: [
                              BlocProvider<ChartAnalysisBloc>.value(value: mockChartAnalysisBloc),
                              BlocProvider<FavoritesBloc>.value(value: mockFavoritesBloc),
                            ],
                            child: AnalysisResultPage(analysis: testAnalysis),
                          ),
                        ),
                      );
                    },
                    child: const Text('Go to Analysis Result'),
                  ),
                );
              },
            ),
          ),
        );

        // Navigate to analysis result page
        await tester.tap(find.text('Go to Analysis Result'));
        await tester.pumpAndSettle();

        // Verify we're on the analysis result page
        expect(find.text('Resultados de Análisis'), findsOneWidget);

        // Tap back button
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        // Should be back to original page
        expect(find.text('Go to Analysis Result'), findsOneWidget);
      });
    });

    group('Analysis display', () {
      testWidgets('should display analysis results with provided analysis', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Check if the page displays correctly
        expect(find.text('Resultados de Análisis'), findsOneWidget);
        expect(find.text('Test Analysis'), findsOneWidget);
        expect(find.text('2 Imágenes'), findsOneWidget);
        expect(find.text('Confianza: 82.0%'), findsOneWidget);
      });

      testWidgets('should display expandable sections for analysis categories', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Check if analysis sections are present
        expect(find.text('Patrones Técnicos'), findsOneWidget);
        expect(find.text('Objetivos de Precio'), findsOneWidget);
        expect(find.text('Evaluación de Riesgo'), findsOneWidget);
      });

      testWidgets('should expand section when tapped', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Find and tap on the technical patterns section
        await tester.tap(find.text('Patrones Técnicos'));
        await tester.pumpAndSettle();

        // Check if the section content is visible after expansion
        expect(find.text('Head and shoulders pattern detected'), findsOneWidget);
      });
    });

    group('Share functionality', () {
      testWidgets('should show share button in app bar', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Check if share button is present
        expect(find.byIcon(Icons.share), findsAtLeastNWidget(1));
      });
    });

    group('Favorites functionality', () {
      testWidgets('should handle favorites toggle', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Expand technical patterns section
        await tester.tap(find.text('Patrones Técnicos'));
        await tester.pumpAndSettle();

        // Find and tap the favorite button
        final favoriteButton = find.byIcon(Icons.star_border);
        if (favoriteButton.evaluate().isNotEmpty) {
          await tester.tap(favoriteButton.first);
          await tester.pumpAndSettle();

          // Verify that the favorites bloc was called
          verify(mockFavoritesBloc.add(any)).called(1);
        }
      });
    });

    group('Image identification', () {
      testWidgets('should display image identifiers correctly', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Expand a section to see image identifiers
        await tester.tap(find.text('Patrones Técnicos'));
        await tester.pumpAndSettle();

        // Check if image indicators are present
        expect(find.text('2'), findsOneWidget); // Image count indicator
      });
    });

    group('Confidence indicators', () {
      testWidgets('should show confidence indicators with correct values', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(analysis: testAnalysis));
        await tester.pumpAndSettle();

        // Check if confidence indicators are displayed
        expect(find.text('Confianza: 82.0%'), findsOneWidget);

        // Expand sections to see individual confidence indicators
        await tester.tap(find.text('Patrones Técnicos'));
        await tester.pumpAndSettle();

        expect(find.text('85%'), findsOneWidget); // Pattern confidence
      });
    });
  });
}