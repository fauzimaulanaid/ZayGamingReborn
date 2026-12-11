//
//  HomeBusinessLogicTests.swift
//  ZayGamingRebornTests
//
//  Created by Muhammad Fauzi Maulana on 11/12/26.
//

import Combine
import XCTest
import Core
import CommonUI
@testable import Home

final class HomeBusinessLogicTests: XCTestCase {

  private var cancellables: Set<AnyCancellable> = []

  override func tearDown() {
    cancellables.removeAll()
    super.tearDown()
  }

  func testGamesTransformerMapsValidResponsesAndFiltersMissingIDs() {
    let transformer = GamesTransformer()
    let responses = [
      GameResponse(
        id: 3498,
        name: "Grand Theft Auto V",
        released: "2013-09-17",
        backgroundImage: "https://example.com/gta5.jpg",
        rating: 4.47
      ),
      GameResponse(
        id: nil,
        name: "Invalid Game",
        released: "2020-01-01",
        backgroundImage: nil,
        rating: 3.0
      ),
      GameResponse(
        id: 4200,
        name: "Portal 2",
        released: "invalid-date",
        backgroundImage: nil,
        rating: 0
      )
    ]

    let games = transformer.transformResponseToDomain(response: responses)

    XCTAssertEqual(games.count, 2)
    XCTAssertEqual(games[0].id, 3498)
    XCTAssertEqual(games[0].gameTitle, "Grand Theft Auto V")
    XCTAssertEqual(games[0].posterUrl, "https://example.com/gta5.jpg")
    XCTAssertNotNil(games[0].releaseDate)
    XCTAssertEqual(games[0].rating, 4.47)

    XCTAssertEqual(games[1].id, 4200)
    XCTAssertEqual(games[1].posterUrl, "")
    XCTAssertNil(games[1].releaseDate)
    XCTAssertNil(games[1].rating)
  }

  func testHomeRepositoryTransformsRemoteDataSourceOutput() {
    let expectedResponses = [
      GameResponse(
        id: 1,
        name: "The Witcher 3",
        released: "2015-05-18",
        backgroundImage: "https://example.com/witcher3.jpg",
        rating: 4.66
      )
    ]
    let remote = MockGamesRemoteDataSource(result: .success(expectedResponses))
    let repository = HomeRepository(remoteDataSource: remote, mapper: GamesTransformer())
    let expectation = expectation(description: "Repository emits mapped games")
    var receivedGames: [GameModel] = []

    repository.execute(request: nil)
      .sink(
        receiveCompletion: { completion in
          if case .failure(let error) = completion {
            XCTFail("Unexpected error: \(error)")
          }
          expectation.fulfill()
        },
        receiveValue: { games in
          receivedGames = games
        }
      )
      .store(in: &cancellables)

    wait(for: [expectation], timeout: 1.0)
    XCTAssertEqual(receivedGames.count, 1)
    XCTAssertEqual(receivedGames.first?.gameTitle, "The Witcher 3")
  }

  func testHomeInteractorDelegatesToRepository() {
    let expectedGame = GameModel(id: 10, posterUrl: "https://example.com/a.jpg", gameTitle: "Hades")
    let repository = MockGamesRepository(result: .success([expectedGame]))
    let interactor = HomeInteractor(repository: repository)
    let expectation = expectation(description: "Interactor emits games")
    var receivedGames: [GameModel] = []

    interactor.getGames()
      .sink(
        receiveCompletion: { completion in
          if case .failure(let error) = completion {
            XCTFail("Unexpected error: \(error)")
          }
          expectation.fulfill()
        },
        receiveValue: { games in
          receivedGames = games
        }
      )
      .store(in: &cancellables)

    wait(for: [expectation], timeout: 1.0)
    XCTAssertEqual(receivedGames, [expectedGame])
  }

  func testHomeViewModelLoadsGamesOnAppear() {
    let expectedGame = GameModel(id: 99, posterUrl: "https://example.com/99.jpg", gameTitle: "Elden Ring")
    let useCase = MockHomeUseCase(result: .success([expectedGame]))
    let viewModel = HomeViewModel(homeUseCase: useCase)
    let expectation = expectation(description: "ViewModel loads games on main queue")

    viewModel.send(.onAppear)
    XCTAssertEqual(viewModel.state.phase, .loading)

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      expectation.fulfill()
    }
    wait(for: [expectation], timeout: 1.0)

    XCTAssertEqual(viewModel.state.phase, .loaded)
    XCTAssertEqual(viewModel.state.games, [expectedGame])
  }

  func testHomeViewModelTransitionsToFailedStateOnError() {
    let useCase = MockHomeUseCase(result: .failure(APIError.invalidURL))
    let viewModel = HomeViewModel(homeUseCase: useCase)
    let expectation = expectation(description: "ViewModel handles failure on main queue")

    viewModel.send(.onAppear)

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      expectation.fulfill()
    }
    wait(for: [expectation], timeout: 1.0)

    if case .failed(let message) = viewModel.state.phase {
      XCTAssertFalse(message.isEmpty)
    } else {
      XCTFail("Expected failed phase, got \(viewModel.state.phase)")
    }
  }

}

private struct MockGamesRemoteDataSource: DataSource {

  typealias Request = Any
  typealias Response = [GameResponse]

  let result: Result<[GameResponse], Error>

  func execute(request: Any?) -> AnyPublisher<[GameResponse], Error> {
    result.publisher.eraseToAnyPublisher()
  }

}

private struct MockGamesRepository: Repository {

  typealias Request = Any
  typealias Response = [GameModel]

  let result: Result<[GameModel], Error>

  func execute(request: Any?) -> AnyPublisher<[GameModel], Error> {
    result.publisher.eraseToAnyPublisher()
  }

}

private final class MockHomeUseCase: HomeUseCase {

  let result: Result<[GameModel], Error>

  init(result: Result<[GameModel], Error>) {
    self.result = result
  }

  func getGames() -> AnyPublisher<[GameModel], Error> {
    result.publisher.eraseToAnyPublisher()
  }

}
