import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/scan_result.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/pressable_button.dart';
import '../widgets/scan_result_card.dart';
import '../widgets/shimmer_box.dart';

enum ScanMode { link, message }

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();

  ScanMode _mode = ScanMode.link;
  bool _isScanning = false;
  String? _error;
  ScanResult? _result;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && mounted) {
      _controller.text = data!.text!;
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _scan() async {
    final input = _controller.text.trim();
    if (input.isEmpty) {
      setState(() => _error = 'Paste a link or message to begin the scan.');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _isScanning = true;
      _error = null;
    });
    try {
      final result = _mode == ScanMode.link
          ? await _apiService.scanUrl(input)
          : await _apiService.scanMessage(input);
      if (!mounted) return;
      await AppStateScope.of(context).addScanResult(result);
      setState(() => _result = result);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final hint = _mode == ScanMode.link
        ? 'Paste a website or short link'
        : 'Paste the message, SMS, or email text';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.softCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Run a quick safety check',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'SafeNet blends reputation signals, AI classification, and custom rules into one readable result.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              SegmentedButton<ScanMode>(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.resolveWith(
                    (states) => states.contains(MaterialState.selected)
                        ? AppTheme.primary.withOpacity(0.16)
                        : Colors.white,
                  ),
                ),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ScanMode.link,
                    icon: Icon(Icons.link_rounded),
                    label: Text('Link Scanner'),
                  ),
                  ButtonSegment(
                    value: ScanMode.message,
                    icon: Icon(Icons.sms_outlined),
                    label: Text('Message Scanner'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() {
                    _mode = selection.first;
                    _result = null;
                    _error = null;
                    _controller.clear();
                  });
                },
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _controller,
                minLines: _mode == ScanMode.message ? 5 : 2,
                maxLines: _mode == ScanMode.message ? 8 : 3,
                decoration: InputDecoration(
                  hintText: hint,
                  suffixIcon: IconButton(
                    onPressed: _controller.clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: PressableButton(
                      label: 'Paste',
                      variant: ButtonVariant.secondary,
                      icon: Icons.content_paste_go_rounded,
                      onPressed: _paste,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PressableButton(
                      label: _isScanning ? 'Scanning...' : 'Scan now',
                      icon: _mode == ScanMode.link
                          ? Icons.radar_rounded
                          : Icons.shield_moon_outlined,
                      onPressed: _isScanning ? null : _scan,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_isScanning) _LoadingPanel(mode: _mode),
        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.softCardDecoration(
              color: AppTheme.danger.withOpacity(0.08),
            ),
            child: Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.danger,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        if (_result != null)
          ScanResultCard(
            result: _result!,
            onFeedback: (verdict) async {
              HapticFeedback.selectionClick();
              await AppStateScope.of(context).recordFeedback(_result!.id, verdict);
              final updated = _result!.copyWith(feedback: verdict);
              if (mounted) {
                setState(() => _result = updated);
              }
            },
          ),
      ],
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel({required this.mode});

  final ScanMode mode;

  @override
  Widget build(BuildContext context) {
    final title = mode == ScanMode.link
        ? 'Checking reputation and link patterns...'
        : 'Classifying message intent and scam signals...';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: const LinearProgressIndicator(minHeight: 8),
          ),
          const SizedBox(height: 18),
          const ShimmerBox(height: 18, widthFactor: 1),
          const SizedBox(height: 12),
          const ShimmerBox(height: 18, widthFactor: 0.85),
          const SizedBox(height: 12),
          const ShimmerBox(height: 18, widthFactor: 0.65),
        ],
      ),
    );
  }
}
