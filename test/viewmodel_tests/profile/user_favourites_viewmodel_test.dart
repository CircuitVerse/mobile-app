import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/enums/view_state.dart';
import 'package:mobile_app/models/failure_model.dart';
import 'package:mobile_app/models/projects.dart';
import 'package:mobile_app/models/user.dart';
import 'package:mobile_app/viewmodels/profile/user_favourites_viewmodel.dart';
import 'package:mockito/mockito.dart';

import '../../setup/test_data/mock_projects.dart';
import '../../setup/test_data/mock_user.dart';
import '../../setup/test_helpers.dart';

void main() {
  group('UserFavouritesViewModelTest -', () {
    setUp(() => registerServices());
    tearDown(() => unregisterServices());

    var _projects = Projects.fromJson(mockProjects);
    var _project = Project.fromJson(mockProject);
    var _user = User.fromJson(mockUser);

    group('onProjectDeleted -', () {
      test('When called, removes project from _userProjects', () {
        var _model = UserFavouritesViewModel();
        _model.userFavourites.addAll(_projects.data);
        _model.onProjectDeleted('1');

        expect(
          _model.userFavourites
              .where((project) => project.id == _project.id)
              .isEmpty,
          true,
        );
      });
    });

    group('fetchUserFavourites -', () {
      test(
        'When first time fetched & service returns success response',
        () async {
          var _mockProjectsApi = getAndRegisterProjectsApiMock();
          when(
            _mockProjectsApi.getUserFavourites('1'),
          ).thenAnswer((_) => Future.value(_projects));

          var _model = UserFavouritesViewModel();
          await _model.fetchUserFavourites(userId: '1');

          verify(_mockProjectsApi.getUserFavourites('1'));
          expect(
            _model.stateFor(_model.FETCH_USER_FAVOURITES),
            ViewState.Success,
          );
          expect(_model.previousUserFavouritesBatch, _projects);
          expect(deepEq(_model.userFavourites, _projects.data), true);
        },
      );

      for (final page in [2, 10, 11]) {
        test('Requests page $page and appends results', () async {
          final api = getAndRegisterProjectsApiMock();
          when(
            api.getUserFavourites('1', page: page),
          ).thenAnswer((_) async => _projects);

          final previous = Projects.fromJson(mockProjects);
          previous.links.next = '{url}?page[number]=$page';
          final model = UserFavouritesViewModel();
          model.previousUserFavouritesBatch = previous;
          model.userFavourites.addAll(previous.data);

          await model.fetchUserFavourites(userId: '1');

          verify(api.getUserFavourites('1', page: page)).called(1);
          expect(
            model.stateFor(model.FETCH_USER_FAVOURITES),
            ViewState.Success,
          );
          expect(model.previousUserFavouritesBatch, _projects);
          expect(model.userFavourites, [...previous.data, ..._projects.data]);
        });
      }

      test(
        'When userId not passed, API calls is made with _currentUser.id',
        () async {
          var _mockLocalStorageService =
              getAndRegisterLocalStorageServiceMock();
          when(_mockLocalStorageService.currentUser).thenReturn(_user);

          var _mockProjectsApi = getAndRegisterProjectsApiMock();
          when(
            _mockProjectsApi.getUserFavourites('1'),
          ).thenAnswer((_) => Future.value(_projects));

          var _model = UserFavouritesViewModel();
          await _model.fetchUserFavourites();

          // verify API call is made with _currentUser.data.id i.e '1'..
          verify(_mockProjectsApi.getUserFavourites('1'));
          expect(
            _model.stateFor(_model.FETCH_USER_FAVOURITES),
            ViewState.Success,
          );
          expect(_model.previousUserFavouritesBatch, _projects);
          expect(deepEq(_model.userFavourites, _projects.data), true);
        },
      );

      test('When service returns error response', () async {
        var _mockProjectsApi = getAndRegisterProjectsApiMock();
        when(
          _mockProjectsApi.getUserFavourites('1'),
        ).thenThrow(Failure('Some Error Occurred!'));

        var _model = UserFavouritesViewModel();
        await _model.fetchUserFavourites(userId: '1');

        // verify Error ViewState with proper error message..
        expect(_model.stateFor(_model.FETCH_USER_FAVOURITES), ViewState.Error);
        expect(
          _model.errorMessageFor(_model.FETCH_USER_FAVOURITES),
          'Some Error Occurred!',
        );
      });
    });
  });
}
