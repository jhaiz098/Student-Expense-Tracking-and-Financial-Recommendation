import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const String _supportEmail = 'studentexpense.support@gmail.com';

const Color _supportPurple = Color(0xFF5B45B5);
const Color _supportDarkPurple = Color(0xFFB9A8FF);

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _concernType = 'Technical Issue';
  bool _isOpeningEmail = false;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _background =>
      _isDark ? const Color(0xFF15131E) : const Color(0xFFF7F7FB);

  Color get _card => _isDark ? const Color(0xFF211D2D) : Colors.white;

  Color get _border =>
      _isDark ? const Color(0xFF393246) : const Color(0xFFE7E4F0);

  Color get _text =>
      _isDark ? const Color(0xFFF5F2FF) : const Color(0xFF29263A);

  Color get _muted =>
      _isDark ? const Color(0xFFB7B2C8) : const Color(0xFF6F6B82);

  Color get _accent => _isDark ? _supportDarkPurple : _supportPurple;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({required String hint, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _muted, fontSize: 13),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: _background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _accent, width: 1.5),
      ),
    );
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isOpeningEmail = true);

    final subject = _subjectController.text.trim();

    final message =
        '''
Hello Support Team,

Concern Type: $_concernType

Subject: $subject

Message:
${_messageController.text.trim()}
''';

    final emailUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query:
          'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        emailUri,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (launched) {
        _subjectController.clear();
        _messageController.clear();

        setState(() {
          _concernType = 'Technical Issue';
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to open an email application on this device.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('Unable to open email application: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isOpeningEmail = false);
      }
    }
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          color: _text,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Contact Support',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        foregroundColor: _text,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.support_agent_rounded,
                        color: _accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How can we help?',
                            style: TextStyle(
                              color: _text,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Send us your questions, concerns, or '
                            'reports about problems you encounter '
                            'while using the app.',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _sectionLabel('Concern Type'),

              DropdownButtonFormField<String>(
                value: _concernType,
                decoration: _inputDecoration(
                  hint: 'Select concern type',
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: _accent,
                    size: 20,
                  ),
                ),
                dropdownColor: _card,
                style: TextStyle(color: _text, fontSize: 13),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: _accent),
                items: const [
                  DropdownMenuItem(
                    value: 'Technical Issue',
                    child: Text('Technical Issue'),
                  ),
                  DropdownMenuItem(
                    value: 'App Usage Question',
                    child: Text('App Usage Question'),
                  ),
                  DropdownMenuItem(
                    value: 'Feature Suggestion',
                    child: Text('Feature Suggestion'),
                  ),
                  DropdownMenuItem(
                    value: 'Other Concern',
                    child: Text('Other Concern'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _concernType = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              _sectionLabel('Subject'),

              TextFormField(
                controller: _subjectController,
                style: TextStyle(color: _text, fontSize: 13),
                decoration: _inputDecoration(
                  hint: 'Enter the subject of your concern',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _sectionLabel('Message'),

              TextFormField(
                controller: _messageController,
                style: TextStyle(color: _text, fontSize: 13),
                maxLines: 6,
                minLines: 5,
                decoration: _inputDecoration(
                  hint: 'Describe your question or concern...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your message.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isOpeningEmail ? null : _sendMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _accent.withValues(alpha: 0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: _isOpeningEmail
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 19),
                  label: Text(
                    _isOpeningEmail ? 'Opening Email...' : 'Send Message',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                'Tapping Send Message opens your email application '
                'with the support message prepared. Review it and '
                'send it using your preferred email account.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
