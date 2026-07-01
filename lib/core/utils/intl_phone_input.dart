import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bassyam/l10n/app_localizations.dart';

class CountryInfo {
  final String flag;
  final String code;
  final String dialCode;
  final String name;

  const CountryInfo({
    required this.flag,
    required this.code,
    required this.dialCode,
    required this.name,
  });
}

class PhoneTextInputFormatter extends TextInputFormatter {
  final String countryCode;

  PhoneTextInputFormatter({required this.countryCode});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final oldText = oldValue.text;
    final newText = newValue.text;
    
    // Strip non-digits
    String cleanNew = newText.replaceAll(RegExp(r'\D'), '');
    String cleanOld = oldText.replaceAll(RegExp(r'\D'), '');
    
    // Handle backspace over spaces gracefully
    if (cleanNew == cleanOld && newText.length < oldText.length) {
      if (cleanNew.isNotEmpty) {
        cleanNew = cleanNew.substring(0, cleanNew.length - 1);
      }
    }
    
    if (countryCode == 'BF') {
      final truncated = cleanNew.length > 8 ? cleanNew.substring(0, 8) : cleanNew;
      final buffer = StringBuffer();
      for (int i = 0; i < truncated.length; i++) {
        buffer.write(truncated[i]);
        if ((i + 1) % 2 == 0 && i + 1 != truncated.length) {
          buffer.write(' ');
        }
      }
      final formatted = buffer.toString();
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    
    // Default fallback: limit to 15 digits
    final truncated = cleanNew.length > 15 ? cleanNew.substring(0, 15) : cleanNew;
    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }
}

class IntlPhoneInput extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onCountryChanged;

  const IntlPhoneInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.onCountryChanged,
  });

  @override
  State<IntlPhoneInput> createState() => _IntlPhoneInputState();
}

class _IntlPhoneInputState extends State<IntlPhoneInput> {
  static const List<CountryInfo> _countries = [
    CountryInfo(flag: '🇧🇫', code: 'BF', dialCode: '+226', name: 'Burkina Faso'),

  ];

  late CountryInfo _selectedCountry;

  @override
  void initState() {
    super.initState();
    // Default to Burkina Faso (BF)
    _selectedCountry = _countries.firstWhere((c) => c.code == 'BF');
  }

  void _showCountryPicker() {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                localizations.selectCountry,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: onSurface,
                ),
              ),
              Divider(color: onSurface.withValues(alpha: 0.1)),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _countries.length,
                  itemBuilder: (context, index) {
                    final country = _countries[index];
                    return ListTile(
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        country.name,
                        style: TextStyle(color: onSurface),
                      ),
                      trailing: Text(
                        country.dialCode,
                        style: TextStyle(
                          color: onSurface.withValues(alpha: 0.54),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedCountry = country;
                          // Clear field when changing country to avoid formatting collisions
                          widget.controller.clear();
                        });
                        if (widget.onCountryChanged != null) {
                          widget.onCountryChanged!(country.dialCode);
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Container(
      decoration: BoxDecoration(
        color: theme.inputDecorationTheme.fillColor ?? const Color(0xFF161719),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Flag and dial code selector
          GestureDetector(
            onTap: _showCountryPicker,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedCountry.flag,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _selectedCountry.dialCode,
                    style: TextStyle(
                      color: onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: onSurface.withValues(alpha: 0.54),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          // Vertical divider
          Container(
            width: 1,
            height: 24,
            color: onSurface.withValues(alpha: 0.1),
          ),
          // Textfield input
          Expanded(
            child: TextField(
              controller: widget.controller,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: onSurface, fontSize: 16),
              inputFormatters: [
                PhoneTextInputFormatter(countryCode: _selectedCountry.code),
              ],
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: null,
                fillColor: Colors.transparent,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
