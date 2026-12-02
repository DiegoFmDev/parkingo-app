import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'core/widgets/parkingo_button.dart';
import 'features/splash/presentation/pages/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configurar orientación y barra de estado
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ParkinGoApp());
}

class ParkinGoApp extends StatelessWidget {
  const ParkinGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      
      // TODO: [Navigation] Reemplazar con Go_router configuration
      home: const SplashPage(),
      
      // Ruta para preview del tema (descomentar para ver)
      // home: const ThemePreviewPage(),
    );
  }
}

/// Página temporal para preview del tema y widgets
/// Esta página será reemplazada por el sistema de navegación con Go_router
class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ParkinGo - Theme Preview'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.margin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con logo
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.cardShadow,
                    ),
                    child: const Icon(
                      Icons.local_parking,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Parkin',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: AppColors.primary,
                            ),
                      ),
                      Text(
                        'Go',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: AppColors.secondary,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    AppConstants.appTagline,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    AppConstants.location,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppConstants.spaceXl),
            const Divider(),
            const SizedBox(height: AppConstants.spaceXl),

            // Colores
            Text(
              'Paleta de Colores',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Wrap(
              spacing: AppConstants.spaceSm,
              runSpacing: AppConstants.spaceSm,
              children: const [
                _ColorChip(label: 'Primary', color: AppColors.primary),
                _ColorChip(label: 'Secondary', color: AppColors.secondary),
                _ColorChip(label: 'Tertiary', color: AppColors.tertiary),
                _ColorChip(label: 'Error', color: AppColors.error),
                _ColorChip(label: 'Surface', color: AppColors.surface),
              ],
            ),

            const SizedBox(height: AppConstants.spaceXl),

            // Botones
            Text(
              'Botones',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppConstants.spaceLg),
            ParkingoButton(
              text: 'Primary Button',
              onPressed: () {},
              fullWidth: true,
              icon: Icons.check,
            ),
            const SizedBox(height: AppConstants.spaceSm),
            ParkingoButton(
              text: 'Secondary Button',
              onPressed: () {},
              variant: ParkingoButtonVariant.secondary,
              fullWidth: true,
            ),
            const SizedBox(height: AppConstants.spaceSm),
            ParkingoButton(
              text: 'Outlined Button',
              onPressed: () {},
              variant: ParkingoButtonVariant.outlined,
              fullWidth: true,
            ),
            const SizedBox(height: AppConstants.spaceSm),
            const ParkingoButton(
              text: 'Loading...',
              onPressed: null,
              isLoading: true,
              fullWidth: true,
            ),
            const SizedBox(height: AppConstants.spaceSm),
            const ParkingoButton(
              text: 'Disabled Button',
              onPressed: null,
              fullWidth: true,
            ),

            const SizedBox(height: AppConstants.spaceXl),

            // Tipografía
            Text(
              'Tipografía',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Text(
              'Display Large',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            Text(
              'Headline Large',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            Text(
              'Headline Medium',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              'Title Small',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              'Body Large - Lorem ipsum dolor sit amet',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Body Medium - Lorem ipsum dolor sit amet',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              'Label Large',
              style: Theme.of(context).textTheme.labelLarge,
            ),

            const SizedBox(height: AppConstants.spaceXl),

            // Cards
            Text(
              'Cards & Containers',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppConstants.spaceLg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Card Title',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Este es un ejemplo de card con el estilo de ParkinGo para Santa Cruz de la Sierra.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppConstants.spaceXl),

            Center(
              child: Text(
                'Versión ${AppConstants.appVersion}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
          ],
        ),
      ),
    );
  }
}

class _ColorChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ColorChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: color,
      labelStyle: TextStyle(
        color: _getContrastColor(color),
      ),
    );
  }

  Color _getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
