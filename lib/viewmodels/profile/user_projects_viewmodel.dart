import 'package:mobile_app/enums/view_state.dart';
import 'package:mobile_app/locator.dart';
import 'package:mobile_app/models/failure_model.dart';
import 'package:mobile_app/models/projects.dart';
import 'package:mobile_app/services/API/projects_api.dart';
import 'package:mobile_app/services/local_storage_service.dart';
import 'package:mobile_app/viewmodels/base_viewmodel.dart';

class UserProjectsViewModel extends BaseModel {
  // ViewState Keys
  String FETCH_USER_PROJECTS = 'fetch_user_projects';

  final ProjectsApi _projectsApi = locator<ProjectsApi>();
  final LocalStorageService _localStorageService =
      locator<LocalStorageService>();

  final List<Project> _userProjects = [];

  List<Project> get userProjects => _userProjects;

  Projects? _previousUserProjectsBatch;

  Projects? get previousUserProjectsBatch => _previousUserProjectsBatch;

  set previousUserProjectsBatch(Projects? previousUserProjectsBatch) {
    _previousUserProjectsBatch = previousUserProjectsBatch;
    notifyListeners();
  }

  void onProjectChanged(Project project) {
    final int index = _userProjects.indexWhere(
      (element) => element.id == project.id,
    );
    if (index == -1) return;
    _userProjects[index] = project;
    notifyListeners();
  }

  void onProjectDeleted(String projectId) {
    _userProjects.removeWhere((_project) => _project.id == projectId);
    notifyListeners();
  }

  Future? fetchUserProjects({String? userId}) async {
    try {
      final previous = previousUserProjectsBatch;
      final page = previous == null ? 1 : previous.links.nextPageNumber;
      if (page == null) return;

      if (previous == null) {
        setStateFor(FETCH_USER_PROJECTS, ViewState.Busy);
      }
      previousUserProjectsBatch = await _projectsApi.getUserProjects(
        userId ?? _localStorageService.currentUser!.data.id,
        page: page,
      );
      userProjects.addAll(previousUserProjectsBatch!.data);
      setStateFor(FETCH_USER_PROJECTS, ViewState.Success);
    } on Failure catch (f) {
      setStateFor(FETCH_USER_PROJECTS, ViewState.Error);
      setErrorMessageFor(FETCH_USER_PROJECTS, f.message);
    }
  }
}
