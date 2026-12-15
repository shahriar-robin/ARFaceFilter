//
//  UIView+Layout.swift
//  ARFaceFilter
//

import UIKit

extension UIView {
    /// Pins the view's edges to the given anchors. Paddings are positive insets.
    func anchorView(top: NSLayoutYAxisAnchor? = nil,
                    left: NSLayoutXAxisAnchor? = nil,
                    bottom: NSLayoutYAxisAnchor? = nil,
                    right: NSLayoutXAxisAnchor? = nil,
                    paddingTop: CGFloat = 0,
                    paddingLeft: CGFloat = 0,
                    paddingBottom: CGFloat = 0,
                    paddingRight: CGFloat = 0,
                    width: CGFloat? = nil,
                    height: CGFloat? = nil) {
        translatesAutoresizingMaskIntoConstraints = false

        if let top { topAnchor.constraint(equalTo: top, constant: paddingTop).isActive = true }
        if let left { leftAnchor.constraint(equalTo: left, constant: paddingLeft).isActive = true }
        if let bottom { bottomAnchor.constraint(equalTo: bottom, constant: -paddingBottom).isActive = true }
        if let right { rightAnchor.constraint(equalTo: right, constant: -paddingRight).isActive = true }
        if let width { widthAnchor.constraint(equalToConstant: width).isActive = true }
        if let height { heightAnchor.constraint(equalToConstant: height).isActive = true }
    }

    func centerX(inView view: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
}
