//
//  MovieListView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

struct MovieListView: View {
    @StateObject private var viewModel = MovieListViewModel()
    @EnvironmentObject private var cacheSyncService: CacheSyncService
    @State private var selectedMovie: Movie?
    @State private var showCacheInfo = false
    var searchBar: some View {
                    HStack {
                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.white.opacity(0.38))
                                .font(.poppinsMedium(size: 16))
                            
                            TextField("Find your next favorite film...", text: $viewModel.searchText)
                                .font(.searchBarText)
                                .foregroundColor(.white)
                                .onSubmit {
                                    if viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 {
                                        viewModel.searchMovies(query: viewModel.searchText)
                                    }
                                }
                                .onChange(of: viewModel.searchText) { _, newValue in
                    if newValue.isEmpty && viewModel.hasSearched {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            if viewModel.searchText.isEmpty {
                                viewModel.clearSearch()
                            }
                        }
                    }
                }
                                .submitLabel(.search)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .fill(Color.white.opacity(0.22))
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                    searchBar
            }
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.8)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {

                // Error Display
                if let errorMessage = viewModel.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.white)
                        Spacer()
                        Button("Dismiss") {
                            viewModel.clearError()
                        }
                        .font(.caption)
                        .foregroundColor(.blue.opacity(0.8))
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                // Content
                if viewModel.showWelcomeMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.poppinsRegular(size: 50))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Search for Movies")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        
                        Text("Enter a movie title to start searching")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else if viewModel.isLoading {
                    ProgressView(viewModel.hasInitialData ? "Loading..." : "Loading popular movies...")
                        .foregroundColor(.white)
                        .padding()
                } else if viewModel.isSearching {
                    ProgressView("Searching...")
                        .foregroundColor(.white)
                        .padding()
                } else if viewModel.movies.isEmpty {
                    StateView(
                        state: viewModel.determineEmptyState(),
                        onRetry: {
                            let currentState = viewModel.determineEmptyState()
                            if currentState == .offlineSearch {
                                // Retry the search with current search text
                                if !viewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    viewModel.searchMovies(query: viewModel.searchText)
                                }
                            } else {
                                // For other states, load initial movies
                                viewModel.loadInitialMovies()
                            }
                        }
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8)
                    ], spacing: 8) {
                            ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, movie in
                                MovieRowView(
                                    movie: movie,
                                    movieEntity: viewModel.getMovieEntity(for: movie)
                                )
                                .onTapGesture {
                                    selectedMovie = movie
                                }
                                .onAppear {
                                    // Trigger load more when approaching the end
                                    if index >= viewModel.movies.count - 4 {
                                        viewModel.loadMoreMovies()
                                    }
                                }
                            }
                            
                            // Loading indicator for pagination
                            if viewModel.isLoadingMore {
                                HStack {
                                    Spacer()
                                    VStack(spacing: 8) {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        Text("Loading more movies...")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    Spacer()
                                }
                                .gridCellColumns(2)
                                .padding(.vertical, 20)
                            }
                            
                            // End of results indicator
                            if !viewModel.canLoadMore && viewModel.hasSearched && !viewModel.movies.isEmpty {
                                HStack {
                                    Spacer()
                                    VStack(spacing: 8) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.green.opacity(0.7))
                                        Text("All results loaded")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.7))
                                        Text("\(viewModel.movies.count) of \(viewModel.totalResults) movies")
                                            .font(.caption2)
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    Spacer()
                                }
                                .gridCellColumns(2)
                                .padding(.vertical, 20)
                            }
                        }
                        .padding(.horizontal, 10)
                    }
                }
                }
            }
            .navigationTitle("Movies")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCacheInfo.toggle()
                    } label: {
                        Image(systemName: "externaldrive.fill")
                            .foregroundColor(.white)
                    }
                }
            }

            .onAppear {
                viewModel.loadInitialMovies()
            }
            .sheet(item: $selectedMovie) { movie in
                MovieDetailView(movieId: movie.imdbID)
            }
            .sheet(isPresented: $showCacheInfo) {
                CacheInfoView()
                    .environmentObject(cacheSyncService)
            }
        }
    }
}

struct MovieRowView: View {
    let movie: Movie
    let movieEntity: MovieEntity?
    
    var body: some View {
        VStack(spacing: 5) {
            // Movie Poster with Play Button Overlay
            ZStack {
                CachedAsyncImage(
                    url: movie.image,
                    movieEntity: movieEntity,
                    movieDetailEntity: nil
                ) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color(.systemGray4)
                }
                .frame(width: 163, height: 145)
                .clipped()
                .cornerRadius(15)
            }
            
            // Movie Info
            VStack(alignment: .leading, spacing: 2) {
                Text(movie.title)
                    .font(.movieTitle)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                
                // Year and Type Section
                HStack(spacing: 4) {
                    Text(movie.year)
                        .font(.movieRating)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("•")
                        .font(.movieRating)
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text(movie.type.capitalized)
                        .font(.movieRating)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(width: 173, height: 190)
        .padding(2)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.black.opacity(0.03))
        )
    }
}

#Preview {
    MovieListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
