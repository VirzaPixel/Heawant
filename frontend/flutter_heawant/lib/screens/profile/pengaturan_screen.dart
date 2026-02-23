import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/theme_provider.dart';
import '../../providers/language_provider.dart';
import '../../l10n/app_localizations.dart';

class PengaturanScreen extends StatefulWidget {
  @override
  _PengaturanScreenState createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          loc.translate('settings'),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            fontFamily: 'Poppins',
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.1),
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
        ),
      ),
      body: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return ListView(
            padding: EdgeInsets.all(16),
            children: [
              // TAMPILAN
              _buildSectionHeader(loc.translate('display'), theme),
              _buildDisplaySettings(theme, themeProvider, languageProvider),
              
              SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
          fontFamily: 'Poppins',
          letterSpacing: 0.5,
        ),
      )
    );
  }

  Widget _buildDisplaySettings(ThemeData theme, ThemeProvider themeProvider, LanguageProvider languageProvider) {
    final loc = AppLocalizations.of(context);
    
    // Map bahasa untuk dropdown
    final Map<String, String> languageMap = {
      'Indonesia': 'id',
      'English': 'en',
    };

    // Dapatkan bahasa saat ini dari provider
    String currentLanguage = languageProvider.getLanguageName();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // MODE GELAP
            _buildSettingSwitch(
              icon: Icons.dark_mode_outlined,
              title: loc.translate('darkMode'),
              subtitle: loc.translate('changeToDarkMode'),
              value: themeProvider.isDarkMode,
              onChanged: (value) async {
                // Update theme provider
                themeProvider.setDarkMode(value);
                
                // Save to shared preferences
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isDarkMode', value);
                
                _showSnackbar(
                  value ? loc.translate('darkModeEnabled') : loc.translate('darkModeDisabled'),
                  theme
                );
              },
              theme: theme,
            ),
            Divider(height: 16, color: theme.dividerColor),
            
            // BAHASA (Hanya 2 pilihan: Indonesia dan Inggris)
            _buildSettingDropdown(
              icon: Icons.language_outlined,
              title: loc.translate('language'),
              subtitle: loc.translate('chooseLanguage'),
              value: currentLanguage,
              options: ['Indonesia', 'English'], // Hanya 2 bahasa
              onChanged: (value) {
                _showLanguageDialog(value, languageMap[value]!, languageProvider);
              },
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required ThemeData theme,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 24,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color ?? Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color ?? Colors.grey[600],
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: theme.colorScheme.primary,
          activeTrackColor: theme.colorScheme.primary.withOpacity(0.5),
        ),
      ],
    );
  }

  Widget _buildSettingDropdown({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
    required ThemeData theme,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 24,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color ?? Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color ?? Colors.grey[600],
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        DropdownButton<String>(
          value: value,
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
          underline: Container(),
          icon: Icon(Icons.arrow_drop_down, color: theme.colorScheme.primary),
          borderRadius: BorderRadius.circular(12),
          dropdownColor: theme.cardColor,
          items: options.map((option) {
            return DropdownMenuItem(
              value: option,
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showLanguageDialog(String languageName, String languageCode, LanguageProvider languageProvider) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.language_outlined,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(height: 20),
              Text(
                loc.translate('selectLanguage'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 12),
              Text(
                '${loc.translate('changeLanguageConfirmation', params: {'language': languageName})}',
                style: TextStyle(
                  fontSize: 16,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        loc.translate('cancel'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: theme.dividerColor),
                        foregroundColor: theme.colorScheme.onSurface,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Set locale berdasarkan kode bahasa
                        if (languageCode == 'en') {
                          languageProvider.setLocale(Locale('en', 'US'));
                        } else {
                          languageProvider.setLocale(Locale('id', 'ID'));
                        }
                        
                        Navigator.pop(context);
                        _showSnackbar(
                          '${loc.translate('languageChanged', params: {'language': languageName})}',
                          theme
                        );
                      },
                      child: Text(
                        loc.translate('confirm'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackbar(String message, ThemeData theme) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
      ),
    );
  }
}