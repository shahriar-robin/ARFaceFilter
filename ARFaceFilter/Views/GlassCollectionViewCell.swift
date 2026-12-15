//
//  GlassCollectionViewCell.swift
//  ARFaceFilter
//

import UIKit

class GlassCollectionViewCell: UICollectionViewCell {

    static let cellID = "GlassCollectionViewCell"
    private let cornerRadius: CGFloat = 18
    private let imagePadding: CGFloat = 8

    let glassFrame = UIImageView()

    //MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isSelected: Bool {
        didSet { updateSelectionAppearance() }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        glassFrame.image = nil
    }

    private func setup() {
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = cornerRadius
        contentView.layer.borderColor = UIColor.systemBlue.cgColor
        contentView.clipsToBounds = true

        // Aspect-fit so wide glasses and square face artwork both keep their shape.
        glassFrame.contentMode = .scaleAspectFit
        contentView.addSubview(glassFrame)
        glassFrame.anchorView(top: contentView.topAnchor,
                              left: contentView.leftAnchor,
                              bottom: contentView.bottomAnchor,
                              right: contentView.rightAnchor,
                              paddingTop: imagePadding,
                              paddingLeft: imagePadding,
                              paddingBottom: imagePadding,
                              paddingRight: imagePadding)
        updateSelectionAppearance()
    }

    private func updateSelectionAppearance() {
        contentView.layer.borderWidth = isSelected ? 3 : 0
    }
}
