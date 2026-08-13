import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

/// Driver home screen with online/offline toggle and ride requests
class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});
  
  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  bool _isOnline = false;
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const _DriverMapScreen(),
    const _EarningsScreen(),
    const _DriverProfileScreen(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _screens[_currentIndex],
          
          // Online/Offline toggle overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: _isOnline ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isOnline ? 'You are Online' : 'You are Offline',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: _isOnline ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Switch(
                      value: _isOnline,
                      onChanged: (value) {
                        setState(() => _isOnline = value);
                        // In production, update driver status in Supabase
                      },
                      activeColor: AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Earnings',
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

/// Driver map screen showing incoming ride requests
class _DriverMapScreen extends StatelessWidget {
  const _DriverMapScreen();
  
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_taxi, size: 100, color: AppColors.textHint),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Driver Map View',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Go online to receive ride requests',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Earnings screen for drivers
class _EarningsScreen extends ConsumerWidget {
  const _EarningsScreen();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).value;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total earnings card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Text(
                      'Total Earnings',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '\$${user?.totalEarnings.toStringAsFixed(2) ?? "0.00"}',
                      style: AppTextStyles.priceLarge,
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Cash',
                              style: AppTextStyles.bodySmall,
                            ),
                            Text(
                              '\$0.00',
                              style: AppTextStyles.priceMedium,
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              'Card',
                              style: AppTextStyles.bodySmall,
                            ),
                            Text(
                              '\$0.00',
                              style: AppTextStyles.priceMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            Text(
              'Recent Trips',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppSpacing.md),
            
            // Trip list placeholder
            Center(
              child: Column(
                children: [
                  Icon(Icons.receipt_long, size: 64, color: AppColors.textHint),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No trips yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Driver profile screen
class _DriverProfileScreen extends ConsumerWidget {
  const _DriverProfileScreen();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final user = ref.watch(authNotifierProvider).value;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Profile'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.driverMode,
              child: Icon(Icons.person, size: 50, color: AppColors.textOnPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            
            Text(user?.fullName ?? 'Driver', style: AppTextStyles.heading2),
            const SizedBox(height: AppSpacing.sm),
            
            // Verification status
            _buildVerificationStatus(user),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Vehicle info
            if (user?.vehicle != null) ...[
              Card(
                child: ListTile(
                  leading: Icon(Icons.directions_car, color: AppColors.primary),
                  title: Text(user!.vehicle!.displayName),
                  subtitle: Text(user.vehicle!.licensePlate),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            
            // Switch to rider mode
            ElevatedButton.icon(
              onPressed: () {
                authNotifier.switchRole(UserRole.rider);
              },
              icon: const Icon(Icons.person),
              label: const Text('Switch to Rider Mode'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.riderMode,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildVerificationStatus(UserModel? user) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    switch (user?.verificationStatus) {
      case VerificationStatus.approved:
        statusColor = AppColors.success;
        statusText = 'Verified';
        statusIcon = Icons.check_circle;
        break;
      case VerificationStatus.pending:
        statusColor = AppColors.warning;
        statusText = 'Pending Review';
        statusIcon = Icons.pending;
        break;
      case VerificationStatus.rejected:
        statusColor = AppColors.error;
        statusText = 'Not Verified';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = AppColors.textHint;
        statusText = 'Not Submitted';
        statusIcon = Icons.help_outline;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(
            statusText,
            style: AppTextStyles.bodyMedium.copyWith(color: statusColor),
          ),
        ],
      ),
    );
  }
}
