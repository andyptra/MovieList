//
//  MovieDetailView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

struct MovieDetailView: View {
    let movieId: String
    @StateObject private var viewModel = MovieDetailViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if let movieDetail = viewModel.movieDetail {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack(alignment: .top, spacing: 16) {
                            CachedAsyncImage(
                                url: movieDetail.image,
                                movieEntity: nil,
                                movieDetailEntity: viewModel.getMovieDetailEntity()
                            ) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Color(.systemGray5)
                            }
                            .frame(width: 120, height: 180)
                            .cornerRadius(12)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text(movieDetail.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(movieDetail.displayYear)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Text(movieDetail.displayRating)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text(movieDetail.displayRuntime)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text(movieDetail.displayGenre)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            if !movieDetail.displayPlot.contains("No plot") {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Plot")
                                        .font(.headline)
                                    
                                    Text(movieDetail.displayPlot)
                                        .font(.body)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Director")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text(movieDetail.displayDirector)
                                    .font(.body)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Cast")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                
                                Text(movieDetail.displayActors)
                                    .font(.body)
                            }
                        }
                        .padding(.horizontal)
                    }
                } else if viewModel.hasError {
                    StateView(
                        state: viewModel.determineErrorState(),
                        onRetry: {
                            viewModel.clearError()
                            viewModel.loadMovieDetail(imdbID: movieId)
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    StateView(state: .empty)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            viewModel.loadMovieDetail(imdbID: movieId)
        }
    }
}

#Preview {
    MovieDetailView(movieId: "tt0111161")
}