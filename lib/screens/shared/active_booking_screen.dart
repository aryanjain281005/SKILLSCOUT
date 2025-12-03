import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../services/otp_service.dart';
import 'submit_review_screen.dart';

/// Active Booking Details - Full service management after acceptance
class ActiveBookingScreen extends StatefulWidget {
  final Booking booking;

  const ActiveBookingScreen({
    super.key,
    required this.booking,
  });

  @override
  State<ActiveBookingScreen> createState() => _ActiveBookingScreenState();
}

class _ActiveBookingScreenState extends State<ActiveBookingScreen> {
  bool _isLoading = false;
  final OTPService _otpService = OTPService();
  String? _clientOTP;

  @override
  void initState() {
    super.initState();
    _checkForOTP();
  }

  Future<void> _checkForOTP() async {
    // Check if there's an OTP for this booking (client side)
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isClient = authProvider.currentUser?.role != 'provider';
    
    if (isClient) {
      final otp = await _otpService.getOTPForBooking(widget.booking.id);
      if (otp != null && mounted) {
        setState(() => _clientOTP = otp);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isProvider = authProvider.currentUser?.role == 'provider';
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Service'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showServiceInfo,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Status Header
            _buildStatusHeader(),
            
            // Show OTP for client if generated
            if (!isProvider && _clientOTP != null) _ClientOTPDisplay(otp: _clientOTP!),
            
            // Service Details Card
            _buildServiceDetails(),
            
            // Customer/Provider Info
            _buildUserInfo(isProvider),
            
            // Quick Actions
            _buildQuickActions(isProvider),
            
            // Chat Section
            _buildChatSection(),
            
            // Additional Options
            if (isProvider) _buildProviderActions(),
            if (!isProvider) _buildClientActions(),
            
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),
      floatingActionButton: _buildMainAction(isProvider),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              size: 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Service Confirmed',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Booking ID: ${widget.booking.id.substring(0, 8).toUpperCase()}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetails() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.work_outline,
                    color: AppTheme.primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.booking.serviceName ?? 'Service',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Scheduled Service',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const Divider(height: 32),
            
            _buildDetailRow(
              Icons.calendar_today,
              'Date & Time',
              DateFormatter.formatDateTime(widget.booking.scheduledDate),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              Icons.access_time,
              'Duration',
              '${widget.booking.hours} hour(s)',
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              Icons.attach_money,
              'Total Amount',
              '₹${widget.booking.totalPrice.toStringAsFixed(2)}',
              valueColor: AppTheme.primaryColor,
            ),
            
            if (widget.booking.notes != null && widget.booking.notes!.isNotEmpty) ...[
              const Divider(height: 32),
              _buildDetailRow(
                Icons.notes,
                'Special Instructions',
                widget.booking.notes!,
                multiline: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
    bool multiline = false,
  }) {
    return Row(
      crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo(bool isProvider) {
    final name = isProvider ? widget.booking.userName : widget.booking.providerName;
    final role = isProvider ? 'Client' : 'Service Provider';
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Text(
            (name ?? 'U')[0].toUpperCase(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        title: Text(
          name ?? 'User',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(role),
        trailing: Icon(
          Icons.verified_user,
          color: AppTheme.successColor,
        ),
      ),
    );
  }

  Widget _buildQuickActions(bool isProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.phone,
              label: 'Call',
              onTap: _makeCall,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              icon: Icons.chat_bubble,
              label: 'Chat',
              onTap: _openChat,
              isPrimary: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              icon: Icons.location_on,
              label: 'Location',
              onTap: _openLocation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatSection() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      child: InkWell(
        onTap: _openChat,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.chat_bubble_outline,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Message',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chat about service details',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProviderActions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Service Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _requestReschedule,
            icon: const Icon(Icons.schedule),
            label: const Text('Request Reschedule'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _reportIssue,
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Report Issue'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              foregroundColor: AppTheme.errorColor,
              side: BorderSide(color: AppTheme.errorColor.withOpacity(0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientActions() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Need Help?',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _modifyBooking,
            icon: const Icon(Icons.edit),
            label: const Text('Modify Booking'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _cancelService,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Cancel Service'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              foregroundColor: AppTheme.errorColor,
              side: BorderSide(color: AppTheme.errorColor.withOpacity(0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildMainAction(bool isProvider) {
    if (!isProvider) return null;
    
    return FloatingActionButton.extended(
      onPressed: _markComplete,
      backgroundColor: AppTheme.successColor,
      icon: const Icon(Icons.check_circle),
      label: const Text(
        'Mark Complete',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  // Action Methods
  void _openChat() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isProvider = authProvider.currentUser?.role == 'provider';
    
    Navigator.pushNamed(
      context,
      '/chat',
      arguments: {
        'bookingId': widget.booking.id,
        'otherUserId': isProvider ? widget.booking.userId : widget.booking.providerId,
        'otherUserName': isProvider ? widget.booking.userName : widget.booking.providerName,
      },
    );
  }

  void _makeCall() {
    // In production, get phone from user profile
    UIUtils.showSuccess(context, 'Calling feature coming soon');
  }

  void _openLocation() {
    // In production, open maps with service location
    UIUtils.showSuccess(context, 'Location feature coming soon');
  }

  void _showServiceInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Service Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildInfoTile('Booking ID', widget.booking.id.substring(0, 8).toUpperCase()),
                  _buildInfoTile('Service', widget.booking.serviceName ?? 'N/A'),
                  _buildInfoTile('Status', 'Confirmed'),
                  _buildInfoTile('Date', DateFormatter.formatDate(widget.booking.scheduledDate)),
                  _buildInfoTile('Time', DateFormatter.formatTime(widget.booking.scheduledDate)),
                  _buildInfoTile('Duration', '${widget.booking.hours} hour(s)'),
                  _buildInfoTile('Amount', '₹${widget.booking.totalPrice.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _requestReschedule() {
    UIUtils.showSuccess(context, 'Reschedule request feature coming soon');
  }

  void _reportIssue() {
    UIUtils.showSuccess(context, 'Issue reporting feature coming soon');
  }

  void _modifyBooking() {
    UIUtils.showSuccess(context, 'Modify booking feature coming soon');
  }

  Future<void> _cancelService() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor),
            ),
            const SizedBox(width: 12),
            const Text('Cancel Service?'),
          ],
        ),
        content: const Text('Are you sure you want to cancel this service? This action cannot be undone and the provider will be notified.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, Keep It'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoading = true);

    try {
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      final success = await bookingProvider.cancelBooking(widget.booking.id);
      
      if (!mounted) return;
      setState(() => _isLoading = false);
      
      if (success) {
        UIUtils.showSuccess(context, 'Service cancelled successfully');
        Navigator.pop(context); // Go back to previous screen
      } else {
        UIUtils.showError(context, bookingProvider.error ?? 'Failed to cancel service');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UIUtils.showError(context, 'Failed to cancel service: $e');
      }
    }
  }

  Future<void> _markComplete() async {
    // Step 1: Provider initiates completion
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Service?'),
        content: const Text(
          'This will generate an OTP for the client. Once they share it with you, enter it to confirm completion.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('Generate OTP'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      // Generate OTP for client
      final otp = await _otpService.generateCompletionOTP(
        widget.booking.id,
        widget.booking.userId,
      );
      
      if (!mounted) return;
      setState(() => _isLoading = false);
      
      // Show success and prompt for OTP entry
      UIUtils.showSuccess(context, 'OTP sent to client! Ask them to share it with you.');
      
      await Future.delayed(const Duration(seconds: 2));
      
      // Step 2: Provider enters OTP received from client
      _showOTPEntryDialog();
      
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        UIUtils.showError(context, 'Failed to generate OTP: $e');
      }
    }
  }
  
  Future<void> _showOTPEntryDialog() async {
    final otpController = TextEditingController();
    
    final enteredOTP = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Enter OTP'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ask the client for the 6-digit OTP and enter it below:'),
            const SizedBox(height: 16),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: '000000',
                border: OutlineInputBorder(),
                counterText: '',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (otpController.text.length == 6) {
                Navigator.pop(context, otpController.text);
              } else {
                UIUtils.showError(context, 'Please enter 6-digit OTP');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('Verify'),
          ),
        ],
      ),
    );
    
    if (enteredOTP == null || !mounted) return;
    
    // Step 3: Verify OTP
    setState(() => _isLoading = true);
    
    final isValid = await _otpService.verifyCompletionOTP(widget.booking.id, enteredOTP);
    
    if (!mounted) return;
    
    if (isValid) {
      // OTP verified - complete the booking
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);
      final success = await bookingProvider.completeBooking(widget.booking.id);
      
      setState(() => _isLoading = false);
      
      if (success) {
        // Auto-prompt review ONLY for clients (not providers)
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final isClient = authProvider.currentUser?.role != 'provider';
        
        // Show review prompt BEFORE popping if client
        if (mounted && isClient) {
          final shouldReview = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  title: Row(
                    children: [
                      Icon(Icons.star, color: AppTheme.accentColor, size: 28),
                      const SizedBox(width: 8),
                      const Text('Rate Your Experience'),
                    ],
                  ),
                  content: const Text(
                    'Would you like to rate and review this provider? Your feedback helps others make better decisions!',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        'Maybe Later',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Leave Review'),
                    ),
                  ],
                ),
              );
              
              // Now pop and navigate
              if (mounted) {
                UIUtils.showSuccess(context, 'Service completed successfully! ✓');
                Navigator.pop(context);
                
                if (shouldReview == true) {
                  await Future.delayed(const Duration(milliseconds: 300));
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubmitReviewScreen(booking: widget.booking),
                      ),
                    );
                  }
                }
              }
            } else {
              // Provider - just show success and pop
              if (mounted) {
                UIUtils.showSuccess(context, 'Service completed successfully! ✓');
                await Future.delayed(const Duration(milliseconds: 500));
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            }
          } else {
            UIUtils.showError(context, 'Failed to complete service');
          }
        } else {
          setState(() => _isLoading = false);
          UIUtils.showError(context, 'Invalid OTP! Please try again.');
        }
      }
    }

/// Widget for displaying client OTP
class _ClientOTPDisplay extends StatelessWidget {
  final String otp;
  
  const _ClientOTPDisplay({required this.otp});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.successColor, AppTheme.successColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Service Completion OTP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share this OTP with the service provider',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              otp,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
                color: AppTheme.successColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: otp));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('OTP copied to clipboard!')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy OTP'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.successColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? AppTheme.primaryColor : Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(
                icon,
                color: isPrimary ? Colors.white : AppTheme.primaryColor,
                size: 28,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: isPrimary ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
