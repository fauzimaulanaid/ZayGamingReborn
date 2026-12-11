//
//  FavoriteBusinessLogicTests.swift
//  ZayGamingRebornTests
//
//  Created by Muhammad Fauzi Maulana on 11/12/26.
//

import Combine
import XCTest
import Core
import CommonUI
@testable import Favorite

final class FavoriteBusinessLogicTests: XCTestCase {

  private var cancellables: Set<AnyCancellable> = []

  override func tearDown() {
    cancellables.removeAll()
    super.tearDown()
  }

  func testFavoriteGameTransformerRoundTrip() {
    let transformer = FavoriteGameTransformer()
    let releaseDate = Date(timeIntervalSince1970: 1_600_000_000)
    let domain = GameModel(
      id: 777,
      posterUrl: "https://example.com/777.jpg",
      gameTitle: "Cyberpunk 2077",
      releaseDate: releaseDate,
      rating: 4.15
    )

    let entity = transformer.transformDomainToEntity(domain: domain)
    XCTAssertEqual(entity.id, 777)
    XCTAssertEqual(entity.gameTitle, "Cyberpunk 2077")
    XCTAssertEqual(entity.posterUrl, "https://example.com/777.jpg")
    XCTAssertEqual(entity.releaseDate, releaseDate)
    XCTAssertEqual(entity.rating, 4.15)

    let mappedDomain = transformer.transformEntityToDomain(entity: entity)
    XCTAssertEqual(mappedDomain, domain)
  }

  func testFavoriteRepositoryMapsEntitiesAndDelegatesMutations() {
    let locale = MockFavoriteLocaleDataSource()
    let repository = FavoriteRepository(locale: locale)
    let game = GameModel(id: 55, posterUrl: "https://example.com/55.jpg", gameTitle: "Hades II")

    let addExpectation = expectation(description: "Added entity")
    var added = false
    repository.addGameToFavorite(game)
      .sink(receiveCompletion: { _ in addExpectation.fulfill() }, receiveValue: { added = $0 })
      .store(in: &cancellables)

    let listExpectation = expectation(description: "Listed mapped games")
    var listedGames: [GameModel] = []
    repository.getFavoriteGames()
      .sink(receiveCompletion: { _ in listExpectation.fulfill() }, receiveValue: { listedGames = $0 })
      .store(in: &cancellables)

    let deleteExpectation = expectation(description: "Deleted game")
    var deleted = false
    repository.deleteGameFromFavorite(gameId: 55)
      .sink(receiveCompletion: { _ in deleteExpectation.fulfill() }, receiveValue: { deleted = $0 })
      .store(in: &cancellables)

    wait(for: [addExpectation, listExpectation, deleteExpectation], timeout: 1.0)
    XCTAssertTrue(added)
    XCTAssertEqual(listedGames, [game])
    XCTAssertTrue(deleted)
    XCTAssertTrue(locale.entities.isEmpty)
  }

  func testFavoriteInteractorFetchesAndDeletesFavorites() {
    let game = GameModel(id: 12, posterUrl: "https://example.com/12.jpg", gameTitle: "Celeste")
    let repository = MockFavoriteRepository(games: [game])
    let interactor = FavoriteInteractor(repository: repository)

    let fetchExpectation = expectation(description: "Favorites fetched")
    var fetchedGames: [GameModel] = []
    interactor.getFavoriteGames()
      .sink(
        receiveCompletion: { _ in fetchExpectation.fulfill() },
        receiveValue: { fetchedGames = $0 }
      )
      .store(in: &cancellables)

    let deleteExpectation = expectation(description: "Favorite deleted")
    var deleted = false
    interactor.deleteGameFromFavorite(gameId: 12)
      .sink(
        receiveCompletion: { _ in deleteExpectation.fulfill() },
        receiveValue: { deleted = $0 }
      )
      .store(in: &cancellables)

    wait(for: [fetchExpectation, deleteExpectation], timeout: 1.0)
    XCTAssertEqual(fetchedGames, [game])
    XCTAssertTrue(deleted)
    XCTAssertEqual(repository.deletedIds, [12])
  }

  func testFavoriteGameViewModelLoadsAndDeletesGame() {
    let first = GameModel(id: 1, posterUrl: "https://example.com/1.jpg", gameTitle: "Game One")
    let second = GameModel(id: 2, posterUrl: "https://example.com/2.jpg", gameTitle: "Game Two")
    let useCase = MockFavoriteUseCase(games: [first, second])
    let viewModel = FavoriteGameViewModel(favoriteUseCase: useCase)

    viewModel.send(.onAppear)
    XCTAssertEqual(viewModel.state.phase, .loaded)
    XCTAssertEqual(viewModel.state.games, [first, second])

    viewModel.send(.deleteSwiped(gameId: 1))
    XCTAssertEqual(viewModel.state.games, [second])
    XCTAssertEqual(useCase.deletedIds, [1])
  }

  func testFavoriteGameViewModelReducerHandlesFailure() {
    let initial = FavoriteGameState(games: [], phase: .loading)
    let updated = FavoriteGameViewModel.reduce(initial, .loadingFailed("Database error"))

    XCTAssertEqual(updated.phase, .failed("Database error"))
  }

}

private final class MockFavoriteLocaleDataSource: FavoriteLocaleDataSourceProtocol {

  private(set) var entities: [FavoriteGameEntity] = []

  func getFavoriteGames() -> AnyPublisher<[FavoriteGameEntity], Error> {
    Just(entities).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func addGameToFavorite(_ favoriteGame: FavoriteGameEntity) -> AnyPublisher<Bool, Error> {
    entities.append(favoriteGame)
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    entities.removeAll { $0.id == id }
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(entities.contains { $0.id == id }).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

}

private final class MockFavoriteRepository: FavoriteRepositoryProtocol {

  var games: [GameModel]
  private(set) var deletedIds: [Int] = []

  init(games: [GameModel]) {
    self.games = games
  }

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error> {
    Just(games).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func addGameToFavorite(_ game: GameModel) -> AnyPublisher<Bool, Error> {
    games.append(game)
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    deletedIds.append(id)
    games.removeAll { $0.id == id }
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func isGameFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    Just(games.contains { $0.id == id }).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

}

private final class MockFavoriteUseCase: FavoriteUseCase {

  var games: [GameModel]
  private(set) var deletedIds: [Int] = []

  init(games: [GameModel]) {
    self.games = games
  }

  func getFavoriteGames() -> AnyPublisher<[GameModel], Error> {
    Just(games).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

  func deleteGameFromFavorite(gameId id: Int) -> AnyPublisher<Bool, Error> {
    deletedIds.append(id)
    games.removeAll { $0.id == id }
    return Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
  }

}
