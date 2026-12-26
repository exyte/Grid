//
//  GridElement+asGridElements.swift
//  ExyteGrid
//
//  Created by Denis Obukhov on 07.05.2020.
//  Copyright © 2020 Exyte. All rights reserved.
//

import SwiftUI

private struct GridCellID: Hashable {
  enum Child: Hashable {
    case sibling(Int)
    case nested(AnyHashable)
  }

  let modelID: AnyHashable
  let keyPath: AnyKeyPath?
  let child: Child
}

extension Array where Element == GridElement {
  func asGridElements(modelID: AnyHashable, keyPath: AnyKeyPath? = nil) -> [GridElement] {
    var sibling = 0
    return map { element in
      let child: GridCellID.Child
      if let nestedID = element.id {
        child = .nested(nestedID)
      } else {
        child = .sibling(sibling)
        sibling += 1
      }
      let id = GridCellID(modelID: modelID, keyPath: keyPath, child: child)
      return GridElement(element.view, id: id)
    }
  }

  private func asGridElements<T: Hashable>(index: inout Int, baseHash: T?) -> [GridElement] {
    let containerItems: [GridElement] =
      map {
        let gridHash: AnyHashable
        if let viewHash = $0.id {
          gridHash = viewHash
        } else {
          gridHash = AnyHashable([baseHash, AnyHashable(index)])
          index += 1
        }
        return GridElement($0.view, id: gridHash)
      }
    return containerItems
  }

  func asGridElements(index: inout Int) -> [GridElement] {
    asGridElements(index: &index, baseHash: Int?.none)
  }
}

extension View {
  func extractContentViews() -> [GridElement] {
    if let container = self as? GridForEachRangeInt {
      return container.contentViews
    } else if let container = self as? GridForEachIdentifiable {
      return container.contentViews
    } else if let container = self as? GridForEachID {
      return container.contentViews
    } else if let container = self as? GridGroupContaining {
      return container.contentViews
    } else if let container = self as? GridBuilderResult {
      return container.contentViews
    }
    return [GridElement(AnyView(self), id: nil)]
  }
}
