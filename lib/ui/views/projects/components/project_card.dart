import 'package:flutter/material.dart';
import 'package:mobile_app/cv_theme.dart';
import 'package:mobile_app/config/environment_config.dart';
import 'package:mobile_app/models/projects.dart';
import 'package:transparent_image/transparent_image.dart';

class ProjectCard extends StatefulWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onPressed,
    this.isHeaderFilled = true,
  });

  final Project project;
  final VoidCallback onPressed;
  final bool isHeaderFilled;

  @override
  _ProjectCardState createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  Widget _buildHeaderChip(String title) {
    return Chip(
      label: Text(title),
      backgroundColor: Colors.black,
      labelStyle: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(color: Colors.white),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: 4,
        horizontal: 12,
      ),
      decoration: BoxDecoration(
        color:
            widget.isHeaderFilled ? CVTheme.primaryColor : Colors.transparent,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(4),
        ),
        border:
            widget.isHeaderFilled
                ? null
                : const Border.fromBorderSide(
                  BorderSide(color: CVTheme.primaryColor),
                ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(
            child: Text(
              widget.project.attributes.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color:
                    Theme.of(context).brightness == Brightness.dark
                        ? widget.isHeaderFilled
                            ? Colors.black
                            : Colors.white
                        : widget.isHeaderFilled
                        ? Colors.white
                        : Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHeaderChip(widget.project.attributes.projectAccessType),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final url = widget.project.attributes.imagePreview.url;
    final hasImage =
        url.isNotEmpty && !url.contains('/assets/empty_project/default-');

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: CVTheme.primaryColor),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        child: AspectRatio(
          aspectRatio: 1.6,
          child:
              hasImage
                  ? FadeInImage.memoryNetwork(
                    fit: BoxFit.cover,
                    placeholder: kTransparentImage,
                    image: _getImageUrl(),
                    imageErrorBuilder:
                        (context, error, stackTrace) => _buildDefaultImage(),
                  )
                  : _buildDefaultImage(),
        ),
      ),
    );
  }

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
    return '$base${widget.project.attributes.imagePreview.url}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(8.0),
        child: Card(
          elevation: 5,
          shadowColor: CVTheme.primaryColorLight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[_buildHeader(), _buildPreview()],
          ),
        ),
      ),
    );
  }
}
