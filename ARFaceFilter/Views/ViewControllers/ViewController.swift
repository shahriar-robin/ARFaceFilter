//
//  ViewController.swift
//  ARFaceFilter
//
//  Created by Shahriar Robin on 21/9/25.
//

import UIKit
import ARKit

private let filterItemSize: CGFloat = 90
private let filterItemSpacing: CGFloat = 10
private let filterStripHeight: CGFloat = 100
private let cameraButtonSize: CGFloat = 75

class ViewController: UIViewController {
    //MARK: - Properties
    private let faceView = ARSCNView()
    private let statusLabel = UILabel()
    private let cameraButton = UIButton()

    private let filters = FaceFilter.all
    private var selectedFilterIndex = 0

    /// Sits at the front of the face mesh. It is created once and moved to each
    /// new face node, so the chosen filter survives losing and finding the face.
    private let faceFrontNode = SCNNode()
    /// Carries the plane with the current filter image.
    private let filterNode = SCNNode()

    private lazy var filterCollection: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: filterItemSize, height: filterItemSize)
        layout.minimumLineSpacing = filterItemSpacing
        let verticalInset = (filterStripHeight - filterItemSize) / 2
        layout.sectionInset = UIEdgeInsets(top: verticalInset, left: filterItemSpacing,
                                           bottom: verticalInset, right: filterItemSpacing)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemGreen
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        return collectionView
    }()

    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        guard ARFaceTrackingConfiguration.isSupported else {
            showUnsupportedMessage()
            return
        }

        faceView.delegate = self
        faceFrontNode.addChildNode(filterNode)
        viewSetup()
        applyFilter(at: selectedFilterIndex)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard ARFaceTrackingConfiguration.isSupported else { return }
        faceView.session.run(ARFaceTrackingConfiguration())
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        faceView.session.pause()
    }

    //MARK: - View Setup
    private func viewSetup() {
        view.addSubview(faceView)
        faceView.anchorView(top: view.topAnchor, left: view.leftAnchor,
                            bottom: view.bottomAnchor, right: view.rightAnchor)

        cameraButton.setImage(UIImage(named: "cameraButton"), for: .normal)
        cameraButton.addTarget(self, action: #selector(homeCameraOptionsTapped), for: .touchUpInside)
        view.addSubview(cameraButton)
        cameraButton.anchorView(bottom: view.safeAreaLayoutGuide.bottomAnchor, paddingBottom: 20,
                                width: cameraButtonSize, height: cameraButtonSize)
        cameraButton.centerX(inView: view)

        filterCollection.register(GlassCollectionViewCell.self,
                                  forCellWithReuseIdentifier: GlassCollectionViewCell.cellID)
        filterCollection.delegate = self
        filterCollection.dataSource = self
        view.addSubview(filterCollection)
        filterCollection.anchorView(left: view.leftAnchor, bottom: cameraButton.topAnchor,
                                    right: view.rightAnchor, paddingBottom: 16,
                                    height: filterStripHeight)
        filterCollection.selectItem(at: IndexPath(item: selectedFilterIndex, section: 0),
                                    animated: false, scrollPosition: [])
    }

    private func showUnsupportedMessage() {
        statusLabel.text = "Face tracking isn't supported on this device."
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        view.addSubview(statusLabel)
        statusLabel.anchorView(left: view.leftAnchor, right: view.rightAnchor,
                               paddingLeft: 24, paddingRight: 24)
        statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
    }

    //MARK: - Filters
    private func applyFilter(at index: Int) {
        let filter = filters[index]
        guard let image = filter.image else {
            assertionFailure("Missing image asset: \(filter.imageName)")
            return
        }
        selectedFilterIndex = index

        // Size the plane from the image's aspect ratio so the artwork isn't stretched.
        let plane = SCNPlane(width: filter.width,
                             height: filter.width * image.size.height / image.size.width)
        plane.firstMaterial?.diffuse.contents = image
        plane.firstMaterial?.isDoubleSided = true

        filterNode.geometry = plane
        filterNode.position = SCNVector3(0, filter.yOffset, filter.zOffset)
    }

    //MARK: - Actions
    @objc func homeCameraOptionsTapped() {
        navigationController?.pushViewController(PreviewVC(), animated: true)
    }
}

//MARK: - ARSCNViewDelegate
extension ViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
        guard anchor is ARFaceAnchor,
              let device = renderer.device,
              let faceGeometry = ARSCNFaceGeometry(device: device) else {
            return nil
        }

        let faceNode = SCNNode(geometry: faceGeometry)
        faceNode.geometry?.firstMaterial?.transparency = 0

        // Only move the shared node here. The filter itself is not reset, so the
        // user's choice is kept when the face is lost and found again.
        faceFrontNode.position = SCNVector3(0, 0, faceNode.boundingBox.max.z)
        faceNode.addChildNode(faceFrontNode)
        return faceNode
    }

    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        guard let faceAnchor = anchor as? ARFaceAnchor,
              let faceGeometry = node.geometry as? ARSCNFaceGeometry else {
            return
        }
        faceGeometry.update(from: faceAnchor.geometry)
    }
}

//MARK: - UICollectionViewDataSource, UICollectionViewDelegate
extension ViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        filters.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GlassCollectionViewCell.cellID,
                                                      for: indexPath) as! GlassCollectionViewCell
        cell.glassFrame.image = filters[indexPath.item].image
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        applyFilter(at: indexPath.item)
    }
}
