//
//  FavoriteViewModel.swift
//  SpellBrowser5e
//
//  Created by Connor Townsend on 4/30/26.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

@MainActor
class FavoritesViewModel: ObservableObject {
    @Published var favoriteIndexes: [String] = []
    private let db = Firestore.firestore()
    
    func loadFavorites() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("favorites").document(userId)
            .collection("spells")
            .getDocuments { snapshot, error in
                if let docs = snapshot?.documents {
                    DispatchQueue.main.async {
                        self.favoriteIndexes = docs.map { $0.documentID }
                    }
                }
            }
    }
    
    func toggleFavorite(index: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let ref = db.collection("favorites").document(userId)
            .collection("spells").document(index)
        
        if favoriteIndexes.contains(index) {
            ref.delete()
            favoriteIndexes.removeAll { $0 == index }
        } else {
            ref.setData(["saved": true])
            favoriteIndexes.append(index)
        }
    }
    
    func isFavorite(_ index: String) -> Bool {
        return favoriteIndexes.contains(index)
    }
}
