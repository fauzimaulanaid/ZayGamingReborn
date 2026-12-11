//
//  DetailBusinessLogicTests.swift
//  ZayGamingRebornTests
//
//  Created by Muhammad Fauzi Maulana on 11/12/26.
//

import Combine
import XCTest
import Core
import CommonUI
@testable import Detail

final class DetailBusinessLogicTests: XCTestCase {

  private var cancellables: Set<AnyCancellable> = []

  override func tearDown() {
    cancellables.removeAll()
    super.tearDown()
  }

  func testGameDetailTransformerMapsAndJoinsNamedFields() {
    let transformer = GameDetailTransformer()
    let response = GameDetailResponse(
      id: 3498,
      description: "An open world action game.",
      website: "https://www.rockstargames.com/V/",
      publishers: [NamedResponse(name: "Rockstar Games"), NamedResponse(name: "")],
      genres: [NamedResponse(name: "Action"), NamedResponse(name: "Adventure")]
    )

    let model = transformer.transformResponseToDomain(response: response)

    XCTAssertEqual(model.id, 3498)
    XCTAssertEqual(model.description, "An open world action game.")
    XCTAssertEqual(model.website, "https://www.rockstargames.com/V/")
    XCTAssertEqual(model.publishers, "Rockstar Games")
    XCTAssertEqual(model.genres, "Action, Adventure")
  }

  func testGameDetailTransformerUsesDashFallbacksForMissingValues() {
    let transformer = GameDetailTransformer()
    let response = GameDetailResponse(id: 1, description: nil, website: nil, publishers: nil, genres: [])

    let model = transformer.transformResponseToDomain(response: response)

    XCTAssertEqual(model.description, "-")
    XCTAssertEqual(model.website, "-")
    XCTAssertEqual(model.publishers, "-")
    XCTAssertEqual(model.genres, "-")
  }

  func testDetailInteractorForwardsDetailAndFavoriteCalls() {
    let sampleGame = GameModel(id: 42, posterUrl: "https://example.com/42.jpg", gameTitle: "Hollow Knight")
    let expectedDetail = GameDetailModel(
      id: 42,
      description: "Explore Hallownest.",
      website: "https://hollowknight.com",
      publishers: "Team Cherry",
      genres: "Metroidvania"
    )
    let repository = MockGameDetailRepository(detailResult: .success(expectedDetail), isFavorite: true)
    let interactor = DetailInteractor(repository: repository)

    let detailExpectation = expectation(description: "Detail fetched")
    var fetchedDetail: GameDetailModel?
    interactor.getGameDetail(gameId: 42)
      .sink(
        receiveCompletion: { _ in detailExpectation.fulfill() },
        receiveValue: { fetchedDetail = $0 }
      )
      .store(in: &cancellables)

    let favoriteExpectation = expectation(description: "Favorite added")
    var addedResult = false
    interactor.addGameToFavorite(sampleGame)
      .sink(
        receiveCompletion: { _ in favoriteExpectation.fulfill() },
        receiveValue: { addedResult = $0 }
      )
      .store(in: &cancellables)

    wait(for: [detailExpectation, favoriteExpectation], timeout: 1.0)
    XCTAssertEqual(fetchedDetail, expectedDetail)
    XCTAssertTrue(addedResult)
    XCTAssertEqual(repository.addedGameIds, [42])
  }

  func testGameDetailViewModelLoadsDetailAndTogglesFavorite() {
    let sampleGame = GameModel(id: 42, posterUrl: "https://example.com/42.jpg", gameTitle: "Hollow Knight")
    let expectedDetail = GameDetailModel(
      id: 42,
      description: "Explore Hallownest.",
      website: "https://hollowknight.com",
      publishers: "Team Cherry",
      genres: "Metroidvania"
    )
    let useCase = MockDetailUseCase(detailResult: .success(expectedDetail), isFavorite: false)
    let viewModel = GameDetailViewModel(game: sampleGame, detailUseCase: useCase)

    let loadExpectation = expectation(description: "Detail and favorite status loaded")
    viewModel.send(.onAppear)
    XCTAssertEqual(viewModel.state.phase, .loading)

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      loadExpectation.fulfill()
    }
    wait(for: [loadExpectation], timeout: 1.0)

    XCTAssertEqual(viewModel.state.phase, .loaded)
    XCTAssertEqual(viewModel.state.detail, expectedDetail)
    XCTAssertFalse(viewModel.state.isFavorite)

    let toggleExpectation = expectation(description: "Favorite toggled")
    viewModel.send(.favoriteTapped)

    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      toggleExpectation.fulfill()
    }
    wait(for: [toggleExpectation], timeout: 1.0)

    XCTAssertTrue(viewModel.state.isFavorite)
  }

}

private final class MockGameDetailRepository: GameDetailRepositoryProtocol {

  let detailResult: Result<GameDetailModel, Error>
  var isFavorite: Bool
  private(set) var addedGameIds: [Int] = []

  init(detailResult: Result<GameDetailModel, Error>, isFavorite: Bool) {
    self.detailResult = detailResult
    self.isFavorite = isFavorite
  }

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    detailResult.publisher.eraseToAnyPublisher()
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    addedGameIds.append(game.id)
    isFavorite = true
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    isFavorite = false
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(isFavorite).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

}

private final class MockDetailUseCase: DetailUseCase {

  let detailResult: Result<GameDetailModel, Error>
  var isFavorite: Bool

  init(detailResult: Result<GameDetailModel, Error>, isFavorite: Bool) {
    self.detailResult = detailResult
    self.isFavorite = isFavorite
  }

  func getGameDetail(gameId id: Int) -> AnyPublisher<GameDetailModel, Error> {
    detailResult.publisher.eraseToAnyPublisher()
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    isFavorite = true
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    isFavorite = false
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(isFavorite).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

}
