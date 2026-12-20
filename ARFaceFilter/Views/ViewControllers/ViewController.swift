//
//  ViewController.swift
//  ARFaceFilter
//
//  Created by Shahriar Robin on 21/9/25.
//

import UIKit
import ARKit

private let planeWidth: CGFloat = 0.13
private let nodeYPosition: Float = 0.022
private let minPositionDistance: Float = 0.0025
private let minScaling: CGFloat = 0.025
private let cellIdentifier = "GlassesCollectionViewCell"
private let glassesCount = 4
private let animationDuration: TimeInterval = 0.25
private let cornerRadius: CGFloat = 10

class ViewController: UIViewController {
    //MARK: - Properties
    var faceView = ARSCNView()
    var statusLabel: UILabel = UILabel()
    var assets = ["glasses0", "glasses1", "glasses2", "glasses3", "glasses4", "glasses5"]
    
    private lazy var glassesPlane: SCNPlane = {
        SCNPlane(width: planeWidth, height: planeWidth)
    }()
    private let glassNode = SCNNode()
    /// Index into `items` of the selected filter.
    private var selectedIndex = 0

    /// Draws the face filters and owns the face node. A `let` so the off-main
    /// ARSCNViewDelegate callbacks can read it.
    private let filterRenderer: SceneKitFilterRenderer? = {
        guard let device = MTLCreateSystemDefaultDevice(), let store = try? FilterStore() else { return nil }
        return SceneKitFilterRenderer(device: device, store: store)
    }()

    /// What the carousel shows: the glasses first, then the filters from filters.json.
    private enum FilterItem {
        case glasses(imageName: String)
        case face(FaceFilter)
    }

    private lazy var items: [FilterItem] =
        assets.map { FilterItem.glasses(imageName: $0) }
        + (filterRenderer?.store.filters.map { FilterItem.face($0) } ?? [])
    
    private var scaling: CGFloat = 1
    
    let cameraButton = UIButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        faceView.delegate = self
        guard ARFaceTrackingConfiguration.isSupported else {
            statusLabel.text = "ARFaceTrackingConfiguration is not supported"
            view.addSubview(statusLabel)
            statusLabel.translatesAutoresizingMaskIntoConstraints = false
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
            return
        }
        // Do any additional setup after loading the view.
        viewSetup()
        faceNodeSetup()
        selectItem(at: selectedIndex)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Running a face tracking session on unsupported hardware fails, so skip it.
        guard ARFaceTrackingConfiguration.isSupported else { return }
        let configuration = ARFaceTrackingConfiguration()
        faceView.session.run(configuration)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        faceView.session.pause()
    }

    //MARK: - View Setup
    private func viewSetup() {
        view.addSubview(faceView)
        faceView.translatesAutoresizingMaskIntoConstraints = false
        
        faceView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        faceView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        faceView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        faceView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        
        faceView.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        statusLabel.centerXAnchor.constraint(equalTo: faceView.centerXAnchor).isActive = true
        statusLabel.centerYAnchor.constraint(equalTo: faceView.centerYAnchor).isActive = true
        
        filterCollectionSetup()
    }
    
    lazy var glassCollections: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = .init(height: (0, 0))
        layout.scrollDirection = .horizontal
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemGreen
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.isSpringLoaded = true
        collectionView.bounces = true
        collectionView.isScrollEnabled = true
        return collectionView
    }()

    private func filterCollectionSetup() {
        cameraButton.setImage(UIImage(named: "cameraButton"), for: .normal)
        view.addSubview(cameraButton)
        cameraButton.anchorView(bottom: view.bottomAnchor, paddingBottom: 30 * SCALE_HEIGHT, width: 75 * SCALE_HEIGHT, height: 75 * SCALE_HEIGHT)
        cameraButton.centerX(inView: view)
        
        cameraButton.addTarget(self, action: #selector(homeCameraOptionsTapped), for: .touchUpInside)
        
        glassCollections.register(GlassCollectionViewCell.self, forCellWithReuseIdentifier: GlassCollectionViewCell.cellID)
        
        view.addSubview(glassCollections)
        glassCollections.anchorView(left: view.leftAnchor, bottom: cameraButton.topAnchor, right: view.rightAnchor, paddingTop: 30, height: 100 * SCALE_HEIGHT)
        
        glassCollections.delegate = self
        glassCollections.dataSource = self
    }
    
    /// Builds the face node once, on the main thread, before the session starts.
    private func faceNodeSetup() {
        guard let faceNode = filterRenderer?.faceNode else {
            statusLabel.text = "Face filters couldn't be loaded"
            return
        }
        glassesPlane.firstMaterial?.isDoubleSided = true
        glassNode.position.z = faceNode.boundingBox.max.z * 3 / 4
        glassNode.position.y = nodeYPosition
        glassNode.geometry = glassesPlane
        faceNode.addChildNode(glassNode)
    }

    private func selectItem(at index: Int) {
        guard items.indices.contains(index) else { return }
        selectedIndex = index
        switch items[index] {
        case .glasses(let imageName):
            filterRenderer?.clear()
            glassNode.isHidden = false
            updateGlasses(named: imageName)
        case .face(let filter):
            glassNode.isHidden = true
            filterRenderer?.apply(filter)
        }
    }

    private func updateGlasses(named imageName: String) {
        guard let image = UIImage(named: imageName) else { return }
        glassesPlane.firstMaterial?.diffuse.contents = image
        // Keep the width fixed and derive the height from the image's aspect ratio
        // so filters with different proportions aren't stretched.
        if image.size.width > 0 {
            glassesPlane.height = planeWidth * image.size.height / image.size.width
        }
    }
    
    @objc func homeCameraOptionsTapped() {
        let vc = PreviewVC()
//        self.present(vc, animated: true)
//        
//        let vc = InboxViewController(viewModel: InboxDefaultViewModel(inboxInfo: info))
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

// These callbacks run on SceneKit's render thread, so they only talk to the
// renderer and never touch UIKit.
extension ViewController: ARSCNViewDelegate {
    nonisolated func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
        guard anchor is ARFaceAnchor else { return nil }
        return filterRenderer?.faceNode
    }
    
    nonisolated func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        guard let faceAnchor = anchor as? ARFaceAnchor else { return }
        filterRenderer?.update(with: faceAnchor)
    }
}


extension ViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GlassCollectionViewCell.cellID, for: indexPath) as! GlassCollectionViewCell
        switch items[indexPath.row] {
        case .glasses(let imageName):
            cell.glassFrame.image = UIImage(named: imageName)
        case .face(let filter):
            let url = filterRenderer?.store.url(for: filter.thumbnail)
            cell.glassFrame.image = url.flatMap { UIImage(contentsOfFile: $0.path(percentEncoded: false)) }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 100, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectItem(at: indexPath.row)
        
        print("\(indexPath.row)")
    }
}



