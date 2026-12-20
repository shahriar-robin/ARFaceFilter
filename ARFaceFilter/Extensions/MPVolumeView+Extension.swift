//
//  MPVolumeView+Extension.swift
//  AR-Face Filter
//
//  Created by Shahriar Robin on 21/9/25.
//

import AVFoundation
import MediaPlayer

extension MPVolumeView {
  static func setVolume(_ volume: Float) {
    let volumeView = MPVolumeView()
    let slider = volumeView.subviews.first(where: { $0 is UISlider }) as? UISlider

    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.01) {
        if slider?.value != 0
        {
            slider?.value = 0
        }
        else
        {
            slider?.value = volume
        }
      
    }
  }
}
