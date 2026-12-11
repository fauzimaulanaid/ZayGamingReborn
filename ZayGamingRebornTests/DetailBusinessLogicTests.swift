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

  func testGameDetailRepositoryDelegatesFavoriteOperations() {
    let sampleGame = GameModel(id: 42, posterUrl: "https://example.com/42.jpg", gameTitle: "Hollow Knight")
    let favoriteRepo = MockGameFavoriteRepository()
    let repository = GameDetailRepository(favoriteRepository: favoriteRepo)

    let addExpectation = expectation(description: "Added favorite")
    var addResult = false
    repository.addGameToFavorite(sampleGame)
      .sink(receiveCompletion: { _ in addExpectation.fulfill() }, receiveValue: { addResult = $0 })
      .store(in: &cancellables)

    let checkExpectation = expectation(description: "Checked favorite")
    var isFavorite = false
    repository.isGameFavorite(gameId: 42)
      .sink(receiveCompletion: { _ in checkExpectation.fulfill() }, receiveValue: { isFavorite = $0 })
      .store(in: &cancellables)

    let deleteExpectation = expectation(description: "Deleted favorite")
    var deleteResult = false
    repository.deleteGameFromFavorite(gameId: 42)
      .sink(receiveCompletion: { _ in deleteExpectation.fulfill() }, receiveValue: { deleteResult = $0 })
      .store(in: &cancellables)

    wait(for: [addExpectation, checkExpectation, deleteExpectation], timeout: 1.0)
    XCTAssertTrue(addResult)
    XCTAssertTrue(isFavorite)
    XCTAssertTrue(deleteResult)
    XCTAssertTrue(favoriteRepo.favoriteIDs.isEmpty)
  }

  func testGameDetailViewModelLoadsDetailAndTogglesFavorite() async {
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

    viewModel.send(.onAppear)
    XCTAssertEqual(viewModel.state.phase, .loading)

    await waitUntil { viewModel.state.phase != .loading }

    XCTAssertEqual(viewModel.state.phase, .loaded)
    XCTAssertEqual(viewModel.state.detail, expectedDetail)
    XCTAssertFalse(viewModel.state.isFavorite)

    viewModel.send(.favoriteTapped)

    await waitUntil { viewModel.state.isFavorite }

    XCTAssertTrue(viewModel.state.isFavorite)
  }

  private func waitUntil(
    timeout: Duration = .seconds(1),
    condition: () -> Bool
  ) async {
    let deadline = ContinuousClock.now + timeout
    while !condition() && ContinuousClock.now < deadline {
      await Task.yield()
      try? await Task.sleep(for: .milliseconds(5))
    }
  }

}

private final class MockGameFavoriteRepository: GameFavoriteRepository {

  private(set) var favoriteIDs: Set<Int> = []

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    favoriteIDs.insert(game.id)
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    favoriteIDs.remove(id)
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(favoriteIDs.contains(id)).setFailureType(to: Error.self).eraseToAnyPublisher()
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
