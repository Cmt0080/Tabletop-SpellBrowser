//
//  SpellListView.swift
//  SpellBrowser5e
//
//  Created by Connor Townsend on 4/5/26.
//

import SwiftUI

struct SpellListView: View {
    @StateObject var viewModel = SpellViewModel()
    @ObservedObject var authViewModel: AuthViewModel
    @State private var searchText = ""
    @State private var selectedLevel: Int? = nil
    @State private var selectedSchool: String? = nil
    
    var filteredSpells: [SpellSummary] {
        viewModel.spells.filter { spell in
            let matchesSearch = searchText.isEmpty || spell.name.lowercased().contains(searchText.lowercased())
            return matchesSearch
        }
    }
    var body: some View {
        NavigationStack {
            if viewModel.isLoading {
                ProgressView("Loading Spells...")
            } else {
                List(filteredSpells) { spell in
                    NavigationLink(destination: SpellDetailView(index: spell.index, viewModel: viewModel)) {
                        Text(spell.name)
                    }
                }
                .navigationTitle("D&D Spells")
                .searchable(text: $searchText, prompt: "Search Spells...")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Logout") {
                            authViewModel.logout()
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.fetchSpells()
        }
    }
}

#Preview {
    SpellListView(authViewModel: AuthViewModel())
}
