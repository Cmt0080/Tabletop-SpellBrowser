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
                        Text (spell.name)
                    }
                }
                .navigationTitle("D&D Spells")
                .searchable(text: $searchText, prompt: "Search Spells...")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Picker("Level", selection: $selectedLevel) {
                            Text("All Levels").tag(Int?.none)
                            Text("Cantrip").tag(Int?.some(0))
                            Text("Level 1").tag(Int?.some(1))
                            Text("Level 2").tag(Int?.some(2))
                            Text("Level 3").tag(Int?.some(3))
                            Text("Level 4").tag(Int?.some(4))
                            Text("Level 5").tag(Int?.some(5))
                            Text("Level 6").tag(Int?.some(6))
                            Text("Level 7").tag(Int?.some(7))
                            Text("Level 8").tag(Int?.some(8))
                            Text("Level 9").tag(Int?.some(9))
                        }
                        .pickerStyle(.menu)
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Logout") {
                            authViewModel.logout()
                        }
                    }
                }
            }
        }
        .onChange(of: selectedLevel) {_, newLevel in
            Task {
                await viewModel.fetchSpells(level: newLevel)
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
