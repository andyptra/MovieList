//
//  Font+Extensions.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

extension Font {
    // MARK: - Poppins Font Family
    
    /// Poppins Medium font with specified size
    static func poppinsMedium(size: CGFloat) -> Font {
        return .custom("Poppins-Medium", size: size)
    }
    
    /// Poppins SemiBold font with specified size
    static func poppinsSemiBold(size: CGFloat) -> Font {
        return .custom("Poppins-SemiBold", size: size)
    }
    
    /// Poppins Regular font with specified size
    static func poppinsRegular(size: CGFloat) -> Font {
        return .custom("Poppins-Regular", size: size)
    }
    
    // MARK: - Common App Font Styles
    
    /// Search bar placeholder text style
    static var searchBarText: Font {
        return poppinsMedium(size: 12)
    }
    

    
    /// Movie title text style
    static var movieTitle: Font {
        return poppinsMedium(size: 10)
    }
    
    /// Movie rating text style
    static var movieRating: Font {
        return poppinsMedium(size: 10)
    }
    
  
}