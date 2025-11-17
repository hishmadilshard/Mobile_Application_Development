import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_icon.dart';
import '../widgets/feature_item.dart';
import 'main_navigation_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to HealthMate'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: const CustomIcon(
                icon: CustomIcons.health,
                size: 60,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            
            const Text(
              'Welcome to HealthMate!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            
            const Text(
              'Your Personal Health Tracker',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            FeatureItem(
              icon: CustomIcons.track,
              title: 'Track Daily Activities',
              subtitle: 'Monitor steps, calories, and water intake',
            ),
            const SizedBox(height: 20),
            
            FeatureItem(
              icon: CustomIcons.insights,
              title: 'View Insights',
              subtitle: 'See your progress with beautiful charts',
            ),
            const SizedBox(height: 20),
            
            FeatureItem(
              icon: CustomIcons.history,
              title: 'History Records',
              subtitle: 'Access your complete health history',
            ),
            const SizedBox(height: 40),
            
            CustomButtons.primaryButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MainNavigationScreen(),
                  ),
                );
              },
              text: 'Get Started',
            ),
            const SizedBox(height: 20),
            
            Consumer<HealthProvider>(
              builder: (context, healthProvider, child) {
                final waterIntake = healthProvider.getTodayWaterIntake();
                final steps = healthProvider.getTodaySteps();
                final calories = healthProvider.getTodayCalories();
                
                return Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          "Today's Preview",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem('Steps', steps.toString(), CustomIcons.steps),
                            _buildStatItem('Water', '${waterIntake}ml', CustomIcons.water),
                            _buildStatItem('Calories', '$calories', CustomIcons.calories),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Start tracking your health journey today!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    Color iconColor = Colors.blue;
    
    if (title == 'Steps') iconColor = Colors.green;
    if (title == 'Water') iconColor = Colors.blue;
    if (title == 'Calories') iconColor = Colors.orange;
    
    return Column(
      children: [
        CustomIcon(icon: icon, color: iconColor, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}