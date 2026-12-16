import 'package:flutter/material.dart';
import 'package:mobile_app/config/environment_config.dart';
import 'package:mobile_app/cv_theme.dart';
import 'package:mobile_app/models/projects.dart';
import 'package:photo_view/photo_view.dart';
import 'package:transparent_image/transparent_image.dart';

class ProjectPreviewFullScreen extends StatelessWidget {
  const ProjectPreviewFullScreen({super.key, required this.project});

  static const String id = 'project_preview_fullscreen_view';
  final Project project;

  Widget _buildDefaultImage() {
    return Image.asset(
      'assets/images/projects/default_project_image.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Color.lerp(CVTheme.primaryColorLight, Colors.white, 0.95),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bolt,
              size: 48,
              color: Color.lerp(CVTheme.primaryColor, Colors.white, 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              'No Image Available',
              style: TextStyle(
                color: Color.lerp(CVTheme.primaryColor, Colors.white, 0.4),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getImageUrl() {
    final base = Uri.parse(
      EnvironmentConfig.CV_API_BASE_URL,
    ).replace(pathSegments: []).toString().replaceAll(RegExp(r'\/+$'), '');
    return '$base${project.attributes.imagePreview.url}';
  }

  @override
  Widget build(BuildContext context) {
    final url = project.attributes.imagePreview.url;
    final hasImage =
        url.isNotEmpty && !url.contains('/assets/empty_project/default-');

    return Scaffold(
      appBar: AppBar(title: Text(project.attributes.name)),
      body: Center(
        child:
            hasImage
                ? PhotoView.customChild(
                  backgroundDecoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  initialScale: 1.0,
                  child: FadeInImage.memoryNetwork(
                    placeholder: kTransparentImage,
                    image: _getImageUrl(),
                    imageErrorBuilder:
                        (context, error, stackTrace) => _buildDefaultImage(),
                  ),
                )
                : _buildDefaultImage(),
      ),
    );
  }
}
