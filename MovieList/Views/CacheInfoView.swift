//
//  CacheInfoView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

struct CacheInfoView: View {
    @EnvironmentObject private var cacheSyncService: CacheSyncService
    @Environment(\.dismiss) private var dismiss
    @State private var showClearConfirmation = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "externaldrive.fill")
                        .font(.poppinsRegular(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Cache Management")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Manage offline data and synchronization")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top)
                
                // Cache Statistics
                VStack(alignment: .leading, spacing: 16) {
                    Text("Cache Statistics")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "film")
                                .foregroundColor(.blue)
                                .frame(width: 20)
                            Text("Cached Movies")
                            Spacer()
                            Text("\(cacheSyncService.cacheStats.movieCount)")
                                .fontWeight(.medium)
                        }
                        
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(.green)
                                .frame(width: 20)
                            Text("Movie Details")
                            Spacer()
                            Text("\(cacheSyncService.cacheStats.detailCount)")
                                .fontWeight(.medium)
                        }
                        
                        if let lastSync = cacheSyncService.lastSyncDate {
                            HStack {
                                Image(systemName: "clock")
                                    .foregroundColor(.orange)
                                    .frame(width: 20)
                                Text("Last Sync")
                                Spacer()
                                Text(lastSync, style: .relative)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                
                // Sync Status
                if cacheSyncService.isSyncing {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Syncing cache...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue.opacity(0.1))
                    )
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button {
                        Task {
                            await cacheSyncService.syncCache()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Sync Cache")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(cacheSyncService.isSyncing)
                    
                    Button {
                        showClearConfirmation = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Clear All Cache")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(cacheSyncService.isSyncing)
                }
                
                Spacer()
                
                // Info Text
                Text("Cache helps you access movies offline. Sync regularly to keep data fresh.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Cache")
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
            cacheSyncService.updateCacheStats()
        }
        .confirmationDialog(
            "Clear All Cache",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All Cache", role: .destructive) {
                cacheSyncService.clearAllCache()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove all cached movies and details. You'll need an internet connection to reload data.")
        }
    }
}

#Preview {
    CacheInfoView()
        .environmentObject(CacheSyncService.shared)
}