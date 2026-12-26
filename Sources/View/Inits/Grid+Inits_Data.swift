//
//  Grid+Inits_Data.swift
//  ExyteGrid
//
//  Created by Denis Obukhov on 07.05.2020.
//  Copyright © 2020 Exyte. All rights reserved.
//

import SwiftUI

extension Grid {
  public init<Data, ID>(
    _ data: Data,
    id: KeyPath<Data.Element, ID>,
    tracks: [GridTrack] = 1,
    contentMode: GridContentMode? = nil,
    flow: GridFlow? = nil,
    packing: GridPacking? = nil,
    spacing: GridSpacing = Constants.defaultSpacing,
    commonItemsAlignment: GridAlignment? = nil,
    contentAlignment: GridAlignment? = nil,
    cache: GridCacheMode? = nil,
    @GridBuilder item: @escaping (Data.Element) -> GridBuilderResult
  ) where Data: RandomAccessCollection, ID: Hashable {
    let itemsBuilder = {
      var occurrences: [AnyHashable: Int] = [:]
      return data.flatMap {
        item($0).contentViews.asGridElements(
          modelID: $0[keyPath: id], keyPath: id, occurrences: &occurrences
        )
      }
    }

    self.init(
      itemsBuilder: itemsBuilder,
      spacing: spacing,
      trackSizes: tracks,
      internalFlow: flow,
      internalPacking: packing,
      internalContentMode: contentMode,
      internalCacheMode: cache,
      internalCommonItemsAlignment: commonItemsAlignment,
      internalContentAlignment: contentAlignment
    )
  }

  public init(
    _ data: Range<Int>,
    tracks: [GridTrack] = 1,
    contentMode: GridContentMode? = nil,
    flow: GridFlow? = nil,
    packing: GridPacking? = nil,
    spacing: GridSpacing = Constants.defaultSpacing,
    commonItemsAlignment: GridAlignment? = nil,
    contentAlignment: GridAlignment? = nil,
    cache: GridCacheMode? = nil,
    @GridBuilder item: @escaping (Int) -> GridBuilderResult
  ) {
    let itemsBuilder = {
      var index = 0
      return data.flatMap {
        item($0).contentViews.asGridElements(index: &index)
      }
    }

    self.init(
      itemsBuilder: itemsBuilder,
      spacing: spacing,
      trackSizes: tracks,
      internalFlow: flow,
      internalPacking: packing,
      internalContentMode: contentMode,
      internalCacheMode: cache,
      internalCommonItemsAlignment: commonItemsAlignment,
      internalContentAlignment: contentAlignment
    )
  }

  public init<Data>(
    _ data: Data,
    tracks: [GridTrack] = 1,
    contentMode: GridContentMode? = nil,
    flow: GridFlow? = nil,
    packing: GridPacking? = nil,
    spacing: GridSpacing = Constants.defaultSpacing,
    commonItemsAlignment: GridAlignment? = nil,
    contentAlignment: GridAlignment? = nil,
    cache: GridCacheMode? = nil,
    @GridBuilder item: @escaping (Data.Element) -> GridBuilderResult
  ) where Data: RandomAccessCollection, Data.Element: Identifiable {
    let itemsBuilder = {
      var occurrences: [AnyHashable: Int] = [:]
      return data.flatMap {
        item($0).contentViews.asGridElements(modelID: $0.id, occurrences: &occurrences)
      }
    }

    self.init(
      itemsBuilder: itemsBuilder,
      spacing: spacing,
      trackSizes: tracks,
      internalFlow: flow,
      internalPacking: packing,
      internalContentMode: contentMode,
      internalCacheMode: cache,
      internalCommonItemsAlignment: commonItemsAlignment,
      internalContentAlignment: contentAlignment
    )
  }
}
