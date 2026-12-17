import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_theme.dart';
import '../../demo/demo_data.dart';
import '../../demo/demo_map.dart';

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key, required this.state});

  final DemoState state;

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _foodController = TextEditingController(text: 'Wedding surplus meals');
  final _quantityController = TextEditingController(text: '40 servings');
  final _expiryController = TextEditingController(text: 'Today, 9 PM');
  final _locationController = TextEditingController(text: 'Indiranagar, Bengaluru');

  String? _selectedId;

  @override
  void dispose() {
    _foodController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  DemoDonation? get _selected {
    final id = _selectedId;
    if (id == null) return null;
    for (final donation in widget.state.donations) {
      if (donation.id == id) return donation;
    }
    return null;
  }

  void _toast(String message) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kPrimaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
    );
  }

  void _postFood() {
    final food = _foodController.text.trim();
    final quantity = _quantityController.text.trim();
    final expiry = _expiryController.text.trim();
    final location = _locationController.text.trim();

    if (food.isEmpty || quantity.isEmpty || expiry.isEmpty || location.isEmpty) {
      _toast('Fill all four fields to post food.');
      return;
    }

    widget.state.addDonation(
      foodName: food,
      quantity: quantity,
      expiry: expiry,
      locationName: location,
    );
    _toast('Posted! Nearby NGOs can now see it on the map.');
    FocusScope.of(context).unfocus();
  }

  void _accept(DemoDonation donation) {
    widget.state.acceptDonation(donation.id);
    setState(() => _selectedId = donation.id);
    _toast('Accepted ${donation.foodName}. NGO side updated instantly.');
  }

  void _deliver(DemoDonation donation) {
    widget.state.deliverDonation(donation.id);
    setState(() => _selectedId = donation.id);
    _toast('Pickup complete. Impact tally updated.');
  }

  void _openNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusXL),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingL,
          AppTheme.spacingM,
          AppTheme.spacingL,
          AppTheme.spacingXL,
        ),
        child: AnimatedBuilder(
          animation: widget.state,
          builder: (context, _) {
            final notifications = widget.state.notifications;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),
                Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded,
                        color: kPrimaryColor),
                    const SizedBox(width: AppTheme.spacingS),
                    Text('Live demo notifications',
                        style: AppTheme.headingS),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.state.clearNotifications,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingS),
                if (notifications.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    child: Center(
                      child: Text(
                        'No notifications yet. Post food or accept a donation.',
                        style: AppTheme.bodyS,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...notifications.map(
                    (message) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor: kPrimaryLight.withValues(alpha: 0.16),
                        child: const Icon(Icons.check_circle_outline,
                            color: kPrimaryColor, size: 20),
                      ),
                      title: Text(message, style: AppTheme.bodyM),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final isDonor = state.role == DemoRole.donor;

        return Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: AppBar(
            toolbarHeight: 76,
            elevation: 0,
            flexibleSpace: Container(
              decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: const Icon(Icons.volunteer_activism_rounded,
                      color: Colors.white),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SurplusServe Demo',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        isDonor
                            ? 'Donor view — post food, watch NGOs respond'
                            : 'NGO view — accept food, arrange pickup',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    tooltip: 'Live notifications',
                    icon: const Icon(Icons.notifications_rounded,
                        color: Colors.white),
                    onPressed: _openNotifications,
                  ),
                  if (state.notifications.isNotEmpty)
                    Positioned(
                      right: 10,
                      top: 14,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: kAccentColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${state.notifications.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppTheme.spacingS),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            children: [
              _buildIntro(isDonor),
              const SizedBox(height: AppTheme.spacingL),
              _buildRoleSwitch(state),
              const SizedBox(height: AppTheme.spacingL),
              _buildTally(state),
              const SizedBox(height: AppTheme.spacingL),
              _buildSteps(state),
              const SizedBox(height: AppTheme.spacingL),
              if (isDonor) _buildDonorPanel(state) else _buildReceiverPanel(state),
              const SizedBox(height: AppTheme.spacingL),
              _buildMapCard(state),
              const SizedBox(height: AppTheme.spacingL),
              _buildActivityList(state),
              const SizedBox(height: AppTheme.spacingL),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/home'),
                  icon: const Icon(Icons.dashboard_outlined),
                  label: const Text('Open full app dashboard'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    foregroundColor: kPrimaryDark,
                    side: const BorderSide(color: kPrimaryColor),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIntro(bool isDonor) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFECFDF5), Color(0xFFFFFBEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(color: kPrimaryLight.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isDonor ? 'Have food left over?' : 'Food nearby, ready for pickup',
            style: AppTheme.headingM.copyWith(color: kPrimaryDark),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            isDonor
                ? 'Post it in 10 seconds. An NGO sees it instantly, accepts it, and you both track the pickup. No real account needed.'
                : 'Switch roles any time. Accept a donation, mark it delivered, and watch the tally stay in sync with the donor side.',
            style: AppTheme.bodyM.copyWith(color: kTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSwitch(DemoState state) {
    return _SectionCard(
      title: '1. Choose your side',
      hint: 'Both sides use the same live demo list.',
      child: SegmentedButton<DemoRole>(
        segments: const [
          ButtonSegment(
            value: DemoRole.donor,
            icon: Icon(Icons.restaurant_rounded),
            label: Text('I am a Donor'),
          ),
          ButtonSegment(
            value: DemoRole.receiver,
            icon: Icon(Icons.volunteer_activism_rounded),
            label: Text('I am an NGO'),
          ),
        ],
        selected: {state.role},
        onSelectionChanged: (values) {
          state.setRole(values.first);
          _toast(values.first == DemoRole.donor
              ? 'Switched to Donor view.'
              : 'Switched to NGO view.');
        },
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) return kPrimaryColor;
            return Colors.white;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return kPrimaryDark;
          }),
        ),
      ),
    );
  }

  Widget _buildTally(DemoState state) {
    final metrics = <MapEntry<String, String>>[
      MapEntry('Posted', '${state.postedCount}'),
      MapEntry('Accepted', '${state.acceptedCount}'),
      MapEntry('Pending', '${state.pendingCount}'),
      MapEntry('Delivered', '${state.deliveredCount}'),
    ];

    return _SectionCard(
      title: 'Live tally — both sides match',
      hint: ' donor posts = NGO sees; NGO accepts = donor is notified.',
      child: Column(
        children: [
          Wrap(
            spacing: AppTheme.spacingM,
            runSpacing: AppTheme.spacingM,
            children: metrics
                .map(
                  (metric) => SizedBox(
                    width: 132,
                    child: _MetricCard(label: metric.key, value: metric.value),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Icon(
                state.isBalanced
                    ? Icons.verified_rounded
                    : Icons.report_problem_rounded,
                color: state.isBalanced ? kSuccessColor : kErrorColor,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: Text(
                  state.isBalanced
                      ? 'In sync: ${state.postedCount} posted • ${state.acceptedCount} accepted • ${state.deliveredCount} delivered'
                      : 'Counts are out of sync — reset the demo.',
                  style: AppTheme.bodyS.copyWith(
                    color: state.isBalanced ? kSuccessColor : kErrorColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSteps(DemoState state) {
    final steps = <MapEntry<String, IconData>>[
      const MapEntry('Post surplus', Icons.add_circle_outline),
      const MapEntry('NGO accepts', Icons.volunteer_activism_outlined),
      const MapEntry('Pickup', Icons.delivery_dining_rounded),
      const MapEntry('Impact', Icons.bar_chart_rounded),
    ];
    final current = state.deliveredCount > 0
        ? 3
        : state.acceptedCount > 0
            ? 2
            : state.postedCount > 4
                ? 1
                : 0;

    return _SectionCard(
      title: 'How this demo works',
      hint: 'Follow the four steps in order.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 620;
          final children = steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final done = index < current;
            final active = index == current;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(
                    vertical: AppTheme.spacingM, horizontal: 6),
                decoration: BoxDecoration(
                  color: active
                      ? kPrimaryColor.withValues(alpha: 0.10)
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  border: Border.all(
                    color: active ? kPrimaryColor : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: done
                          ? kSuccessColor
                          : active
                              ? kPrimaryColor
                              : Colors.grey.shade300,
                      child: Icon(
                        done ? Icons.check : step.value,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      step.key,
                      style: AppTheme.captionM.copyWith(
                        color: active ? kPrimaryDark : kTextSecondary,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }).toList();

          return wide
              ? Row(children: children)
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: steps.asMap().entries.map((entry) {
                    final index = entry.key;
                    final step = entry.value;
                    final done = index < current;
                    final active = index == current;
                    return SizedBox(
                      width: (constraints.maxWidth - 16) / 2,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: active
                              ? kPrimaryColor.withValues(alpha: 0.10)
                              : Colors.grey.shade50,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusM),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: done
                                  ? kSuccessColor
                                  : active
                                      ? kPrimaryColor
                                      : Colors.grey.shade300,
                              child: Icon(
                                done ? Icons.check : step.value,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                step.key,
                                style: AppTheme.captionM.copyWith(
                                  fontWeight: active
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
        },
      ),
    );
  }

  Widget _buildDonorPanel(DemoState state) {
    return _SectionCard(
      title: '2. Post surplus food',
      hint: 'Pretend you are a hotel/event with extra food.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fields = <Widget>[
            TextField(
              controller: _foodController,
              decoration: const InputDecoration(
                labelText: 'What food?',
                prefixIcon: Icon(Icons.food_bank_outlined),
              ),
            ),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'How much?',
                prefixIcon: Icon(Icons.numbers_rounded),
              ),
            ),
            TextField(
              controller: _expiryController,
              decoration: const InputDecoration(
                labelText: 'Best before',
                prefixIcon: Icon(Icons.schedule_rounded),
              ),
            ),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Pickup location',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (constraints.maxWidth > 620)
                Wrap(
                  spacing: AppTheme.spacingM,
                  runSpacing: AppTheme.spacingM,
                  children: fields
                      .map((field) => SizedBox(
                            width: (constraints.maxWidth - 56) / 2,
                            child: field,
                          ))
                      .toList(),
                )
              else
                ...fields.map(
                  (field) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                    child: field,
                  ),
                ),
              const SizedBox(height: AppTheme.spacingM),
              ElevatedButton.icon(
                onPressed: _postFood,
                icon: const Icon(Icons.rocket_launch_rounded),
                label: const Text('Post surplus food'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: AppTheme.spacingS),
              Text(
                'A new pin appears on the map and an NGO notification fires instantly.',
                style: AppTheme.bodyS,
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReceiverPanel(DemoState state) {
    final available = state.donations
        .where((donation) => donation.status == DemoDonationStatus.available)
        .toList();
    final accepted = state.donations
        .where((donation) => donation.status == DemoDonationStatus.accepted)
        .toList();

    return _SectionCard(
      title: '2. Accept food near you',
      hint: 'Tap Accept — the donor tally updates on the same screen.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (available.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: Text(
                'Nothing available right now. Switch to Donor and post food, or wait for the seeded donations.',
                style: AppTheme.bodyM,
                textAlign: TextAlign.center,
              ),
            )
          else
            ...available.map(
              (donation) => _DonationTile(
                donation: donation,
                selected: _selectedId == donation.id,
                onTap: () =>
                    setState(() => _selectedId = donation.id),
                actionLabel: 'Accept',
                actionIcon: Icons.check_circle_outline,
                onAction: () => _accept(donation),
              ),
            ),
          if (accepted.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingM),
            Text('Accepted — arrange pickup',
                style: AppTheme.headingS.copyWith(fontSize: 16)),
            const SizedBox(height: AppTheme.spacingS),
            ...accepted.map(
              (donation) => _DonationTile(
                donation: donation,
                selected: _selectedId == donation.id,
                onTap: () =>
                    setState(() => _selectedId = donation.id),
                actionLabel: 'Mark delivered',
                actionIcon: Icons.delivery_dining_rounded,
                onAction: () => _deliver(donation),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMapCard(DemoState state) {
    return _SectionCard(
      title: '3. Live map (fake locations)',
      hint: 'Tap any pin to see what is available. No API key needed.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: SizedBox(
          height: 340,
          child: DemoMap(
            donations: state.donations,
            role: state.role,
            selected: _selected,
            onDonationTap: (donation) {
              setState(() => _selectedId = donation.id);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActivityList(DemoState state) {
    return _SectionCard(
      title: '4. Activity feed',
      hint: 'Every action is shared by both roles.',
      child: Column(
        children: state.donations.reversed.map((donation) {
          final color = donation.status == DemoDonationStatus.delivered
              ? kSuccessColor
              : donation.status == DemoDonationStatus.accepted
                  ? kSecondaryColor
                  : kWarningColor;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Text(donation.emoji, style: const TextStyle(fontSize: 18)),
            ),
            title: Text(
              donation.foodName,
              style: AppTheme.bodyM.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${donation.quantity} • ${donation.distanceKm} km • ${donation.statusLabel}',
              style: AppTheme.bodyS,
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
            onTap: () => setState(() => _selectedId = donation.id),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.hint,
    required this.child,
  });

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTheme.headingS),
          const SizedBox(height: 4),
          Text(hint, style: AppTheme.bodyS),
          const SizedBox(height: AppTheme.spacingL),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: AppTheme.spacingM, horizontal: AppTheme.spacingS),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.headingM.copyWith(color: kPrimaryDark),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTheme.captionM),
        ],
      ),
    );
  }
}

class _DonationTile extends StatelessWidget {
  const _DonationTile({
    required this.donation,
    required this.selected,
    required this.onTap,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final DemoDonation donation;
  final bool selected;
  final VoidCallback onTap;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      decoration: BoxDecoration(
        color: selected
            ? kPrimaryColor.withValues(alpha: 0.07)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: selected ? kPrimaryColor : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: kAccentColor.withValues(alpha: 0.14),
          child: Text(donation.emoji, style: const TextStyle(fontSize: 18)),
        ),
        title: Text(
          donation.foodName,
          style: AppTheme.bodyM.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${donation.quantity} • ${donation.distanceKm} km away\n${donation.locationName} • ${donation.expiry}',
          style: AppTheme.bodyS,
        ),
        isThreeLine: true,
        onTap: onTap,
        trailing: ElevatedButton.icon(
          onPressed: onAction,
          icon: Icon(actionIcon, size: 16),
          label: Text(actionLabel),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            textStyle: AppTheme.captionM.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
