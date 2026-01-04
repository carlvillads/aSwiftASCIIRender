//
//  SceneViewContainer.swift
//  asciiRender
//
//  Created by Carl Villads Priisholm on 03/01/2026.
//

import SwiftUI
import SceneKit

struct SceneViewContainer: NSViewRepresentable {
    var modelURL: URL?

    func makeNSView(context: Context) -> SCNView {
        let scnView = SCNView(frame: .zero, options: nil)
        
        let scene = SCNScene()
        scnView.scene = scene
        scnView.allowsCameraControl = true
        scnView.backgroundColor = .black
        
        // Add a default object
        let geometry = SCNTorus(ringRadius: 1.0, pipeRadius: 0.4)
        let node = SCNNode(geometry: geometry)
        node.name = "targetNode"
        addSpinAnimation(to: node)
        scene.rootNode.addChildNode(node)
        
        // Add lighting
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.light?.intensity = 600
        lightNode.position = SCNVector3(10, 10, 10)
        scene.rootNode.addChildNode(lightNode)
        
        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.intensity = 40
        scene.rootNode.addChildNode(ambientNode)
        
        if let technique = createASCIITechnique() {
            scnView.technique = technique
            
            if let atlas = TextureGenerator.generateSortedAtlas() {
                technique.setObject(atlas, forKeyedSubscript: "ascii_tex_symbol" as NSCopying)
                technique.setObject(NSNumber(value: TextureGenerator.sortedCharCount), forKeyedSubscript: "numCharsInput" as NSCopying)
            }
        }
        return scnView
    }
    
    func updateNSView(_ nsView: SCNView, context: Context) {
        guard let scene = nsView.scene else { return }
        
        if let url = modelURL {
            let currentTarget = scene.rootNode.childNode(withName: "targetNode", recursively: false)
            
            if currentTarget?.value(forUndefinedKey: "sourceURL") as? String != url.absoluteString {
                currentTarget?.removeFromParentNode()
                
                if let newScene = try? SCNScene(url: url, options: nil) {
                    let containerNode = SCNNode()
                    
                    for child in newScene.rootNode.childNodes {
                        containerNode.addChildNode(child)
                    }
                    
                    // Normalize scale
                    let (minVec, maxVec) = containerNode.boundingBox
                    let size = SCNVector3(maxVec.x - minVec.x, maxVec.y - minVec.y, maxVec.z - minVec.z)
                    let maxDimension = max(size.x, max(size.y, size.z))
                    
                    if maxDimension > 0 {
                        let scale = 2.0 / Float(maxDimension)
                        containerNode.scale = SCNVector3(scale, scale, scale)
                    }
                    
                    containerNode.name = "targetNode"
                    containerNode.setValue(url.absoluteString, forUndefinedKey: "sourceURL")
                    
                    addSpinAnimation(to: containerNode)
                    scene.rootNode.addChildNode(containerNode)
                } else {
                    print("Failed to load model from \(url)")
                }
            }
        }
    }
    
    func addSpinAnimation(to node: SCNNode) {
        node.removeAllAnimations()

        let spin = CABasicAnimation(keyPath: "rotation")
        spin.toValue = NSValue(scnVector4: SCNVector4(1, 1, 0, Float.pi * 2))
        spin.duration = 30
        spin.repeatCount = .infinity
        node.addAnimation(spin, forKey: "spin")
    }
    
    func createASCIITechnique() -> SCNTechnique? {
        let techniqueDict: [String: Any] = [
            "passes": [
                "ascii_pass": [
                    "draw": "DRAW_QUAD",
                    "metalVertexShader": "ascii_vertex",
                    "metalFragmentShader": "ascii_fragment",
                    "inputs": [
                        "sceneSampler": "COLOR",
                        "asciiSampler": "ascii_tex_symbol"
                    ],
                    "outputs": [
                        "color": "COLOR"
                    ]
                ]
            ],
            "symbols": [
                "ascii_tex_symbol": [
                    "type": "sampler2D"
                ],
                "numCharsInput": [
                    "type": "float"
                ]
            ],
            "sequence": ["ascii_pass"]
        ]
        
        return SCNTechnique(dictionary: techniqueDict)
    }
}

