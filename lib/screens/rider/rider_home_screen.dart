import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

/// Rider home screen with map and ride request options
class RiderHomeScreen extends ConsumerStatefulWidget {
  const RiderHomeScreen({super.key});
  
  @override
  ConsumerState<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends ConsumerState<RiderHomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const _RiderMapScreen(),
    const _RideHistoryScreen(),
    const _ProfileScreen(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Request',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Map screen for requesting rides
class _RiderMapScreen extends StatelessWidget {
  const _RiderMapScreen();
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Map placeholder - in production, use GoogleMap widget
        Container(
          color: AppColors.background,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map, size: 100, color: AppColors.textHint),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Map View',
                  style: AppTextStyles.heading3.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Google Maps integration required',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ),
        
        // Request ride button
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.cardRadius * 2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Where to?',
                    style: AppTextStyles.heading3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/set-destination');
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Enter Destination'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ride history screen
class _RideHistoryScreen extends ConsumerWidget {
  const _RideHistoryScreen();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride History'),
      ),
      body: FutureBuilder<List<RideModel>>(
        future: ref.read(rideServiceProvider).getRideHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(height: AppSpacing.md),
                  Text('Failed to load history'),
                ],
              ),
            );
          }
          
          final rides = snapshot.data ?? [];
          
          if (rides.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: AppColors.textHint),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No rides yet',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: rides.length,
            itemBuilder: (context, index) {
              final ride = rides[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getTierColor(ride.tier),
                    child: Icon(Icons.local_taxi, color: AppColors.textOnPrimary),
                  ),
                  title: Text(ride.dropoffAddress),
                  subtitle: Text(
                    '${ride.tier.name} • \$${ride.proposedFare.toStringAsFixed(2)}',
                  ),
                  trailing: Chip(
                    label: Text(
                      _getStatusText(ride.status),
                      style: const TextStyle(fontSize: 12, color: AppColors.textOnPrimary),
                    ),
                    backgroundColor: _getStatusColor(ride.status),
                  ),
                  onTap: () {
                    // Navigate to ride details
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
  
  Color _getTierColor(RideTier tier) {
    switch (tier) {
      case RideTier.economy:
        return AppColors.economy;
      case RideTier.comfort:
        return AppColors.comfort;
      case RideTier.premium:
        return AppColors.premium;
    }
  }
  
  String _getStatusText(RideStatus status) {
    switch (status) {
      case RideStatus.completed:
        return 'Completed';
      case RideStatus.cancelled:
        return 'Cancelled';
      case RideStatus.rated:
        return 'Rated';
      default:
        return status.name;
    }
  }
  
  Color _getStatusColor(RideStatus status) {
    switch (status) {
      case RideStatus.completed:
      case RideStatus.rated:
        return AppColors.success;
      case RideStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }
}

/// Profile screen placeholder
class _ProfileScreen extends ConsumerWidget {
  const _ProfileScreen();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authNotifier.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/auth');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, size: 50, color: AppColors.textOnPrimary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('User Profile', style: AppTextStyles.heading2),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: () {
                // Switch to driver mode
                authNotifier.switchRole(UserRole.driver);
              },
              icon: const Icon(Icons.drive_eta),
              label: const Text('Switch to Driver Mode'),
            ),
          ],
        ),
      ),
    );
  }
}
