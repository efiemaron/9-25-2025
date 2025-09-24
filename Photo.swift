//
//  Photo.swift
//  maronApp
//
//  Created by Efiemaron Oparison on 8/23/24.
//

import Foundation

struct Photo {
    var id: String?
    var imageURLString: String?
    var description: String?
    
    var dictionary: [String: Any] {
        return [
            "id": id ?? "",
            "imageURLString": imageURLString ?? "",
            "description": description ?? ""
        ]
    }
}
