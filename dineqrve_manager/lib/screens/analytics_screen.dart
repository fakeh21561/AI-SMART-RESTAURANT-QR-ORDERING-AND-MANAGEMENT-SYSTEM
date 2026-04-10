import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../models/analytics.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<PopularItem> popularItems = [];
  List<PeakHour> peakHours = [];
  SalesPrediction? prediction;
  bool isLoading = true;
  bool isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => isLoading = true);

    try {
      // Load all data in parallel with proper typing
      final items = await AIService.getPopularItems();
      final hours = await AIService.getPeakHours();
      final salesPrediction = await AIService.getSalesPrediction();

      setState(() {
        popularItems = items; // Now properly typed
        peakHours = hours; // Now properly typed
        prediction = salesPrediction;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading analytics: $e');
      setState(() => isLoading = false);
      _showError('Failed to load analytics: $e');
    }
  }

  Future<void> runAnalysis() async {
    setState(() => isAnalyzing = true);

    final success = await AIService.runAnalysis();

    if (success) {
      _showMessage('AI analysis completed successfully');
      loadData();
    } else {
      _showError('AI analysis failed');
    }

    setState(() => isAnalyzing = false);
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Analytics'),
        backgroundColor: const Color(0xFF1A237E),
        actions: [
          IconButton(
            icon: isAnalyzing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.auto_awesome),
            onPressed: isAnalyzing ? null : runAnalysis,
            tooltip: 'Run AI Analysis',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sales Prediction Card
                  if (prediction != null) _buildPredictionCard(),

                  const SizedBox(height: 20),

                  // Popular Items
                  _buildSectionTitle('🔥 Popular Items', Icons.trending_up),
                  const SizedBox(height: 10),
                  _buildPopularItems(),

                  const SizedBox(height: 20),

                  // Peak Hours
                  _buildSectionTitle('⏰ Peak Hours', Icons.access_time),
                  const SizedBox(height: 10),
                  _buildPeakHours(),

                  const SizedBox(height: 20),

                  // AI Insights
                  _buildSectionTitle('💡 AI Insights', Icons.lightbulb),
                  const SizedBox(height: 10),
                  _buildInsights(),
                ],
              ),
            ),
    );
  }

  Widget _buildPredictionCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple[700]!, Colors.purple[900]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_graph, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Sales Prediction',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Predicted Sales',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      'RM ${prediction!.predictedSales.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                      'Confidence',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '${prediction!.confidence.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'For ${prediction!.date}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularItems() {
    if (popularItems.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'No popularity data yet.\nPlace some orders to generate insights.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(
      children: popularItems.map((item) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.amber[100],
              child: Text(
                '${item.popularityScore.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
            title: Text(item.name),
            subtitle: Text(
              '${item.orderCount} orders • ${item.totalQuantity} sold',
            ),
            trailing: Text(
              'RM ${item.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPeakHours() {
    if (peakHours.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(
              'No peak hour data yet.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Column(
      children: peakHours.take(5).map((hour) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  hour.avgOrders.toStringAsFixed(1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
            title: Text('${hour.dayName}, ${hour.timeRange}'),
            subtitle: Text(
              'Confidence: ${hour.confidence.toStringAsFixed(1)}%',
            ),
            trailing: Icon(
              Icons.trending_up,
              color: hour.avgOrders > 5 ? Colors.green : Colors.orange,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInsights() {
    final insights = <String>[];

    if (popularItems.isNotEmpty) {
      insights.add('⭐ ${popularItems.first.name} is your most popular item');
    }

    if (peakHours.isNotEmpty) {
      final busiest = peakHours.first;
      insights.add(
        '⏰ Busiest time: ${busiest.dayName}s at ${busiest.timeRange}',
      );
    }

    if (prediction != null && prediction!.predictedSales > 0) {
      final trend = prediction!.predictedSales > 1000 ? 'up' : 'down';
      insights.add('📈 Sales expected to go $trend tomorrow');
    }

    if (insights.isEmpty) {
      insights.add('🤖 Keep selling to generate AI insights');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: insights.map((insight) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(child: Text(insight)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1A237E)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
