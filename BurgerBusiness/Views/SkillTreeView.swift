//
//  SkillTreeView.swift
//  BurgerBusiness
//
//  Created by Jonas on 28.12.25.
//
import SwiftUI

struct SkillTreeView: View {
    @Bindable var gameManager: GameManager

    @State private var zoomScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastDragValue: DragGesture.Value?
    @State private var showPopup = false
    @State private var popupMessage = ""
    @State private var selectedNode: SkillNode?

    private let nodeWidth: CGFloat = 220
    private let nodeHeight: CGFloat = 160
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.02)

                Canvas { context, size in
                    let nodes = gameManager.skillNodes
                    let links = gameManager.skillLinks
                    let nodeByID = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })

                    for link in links {
                        guard let fromNode = nodeByID[link.from],
                              let toNode   = nodeByID[link.to] else { continue }

                        let fromCenter = point(for: fromNode.position, in: size)
                        let toCenter   = point(for: toNode.position, in: size)
                        let dx = toCenter.x - fromCenter.x
                        let dy = toCenter.y - fromCenter.y
                        let length = max(sqrt(dx*dx + dy*dy), 0.0001)
                        let ux = dx / length
                        let uy = dy / length

                        let start = CGPoint(
                            x: fromCenter.x + ux * (nodeWidth / 2),
                            y: fromCenter.y + uy * (nodeHeight / 2)
                        )

                        let end = CGPoint(
                            x: toCenter.x - ux * (nodeWidth / 2),
                            y: toCenter.y - uy * (nodeHeight / 2)
                        )

                        var path = Path()
                        path.move(to: start)
                        path.addLine(to: end)

                        context.stroke(
                            path,
                            with: .color(.gray.opacity(0.7)),
                            lineWidth: 2
                        )
                    }
                }

                // Nodes
                ForEach(gameManager.skillNodes) { node in
                    let screenPoint = point(for: node.position, in: geo.size)

                    SkillNodeView(
                        node: node,
                        canAfford: canAfford(node),
                        isUnlocked: isUnlocked(node)
                    ) {
                        tap(node: node)
                    }
                    .position(screenPoint)
                }
            }
            .gesture(zoomGesture.simultaneously(with: panGesture))
            .alert(popupMessage, isPresented: $showPopup, actions: {
                if let node = selectedNode,
                   let burger = gameManager.burger(for: node.id),
                   !burger.isUnlocked,
                   canAfford(node) {
                    Button("Abbrechen", role: .cancel) { showPopup = false }
                    Button("Bestätigen") { confirmUpgrade() }
                } else {
                    Button("OK", role: .cancel) { showPopup = false }
                }
            })
        }
    }

    // MARK: - Coordinate transform
    private func point(for logical: CGPoint, in size: CGSize) -> CGPoint {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let scaled = CGPoint(x: logical.x * zoomScale, y: logical.y * zoomScale)
        return CGPoint(x: center.x + scaled.x + offset.width,
                       y: center.y + scaled.y + offset.height)
    }

    // MARK: - Gestures
    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                zoomScale = min(max(value.magnitude, 0.5), 3.0)
            }
    }

    private var panGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if let last = lastDragValue {
                    let dx = value.translation.width - last.translation.width
                    let dy = value.translation.height - last.translation.height
                    offset.width += dx
                    offset.height += dy
                }
                lastDragValue = value
            }
            .onEnded { _ in
                lastDragValue = nil
            }
    }

    // MARK: - Game logic hooks
    private func canAfford(_ node: SkillNode) -> Bool {
        guard let burger = gameManager.burger(for: node.id) else { return false }
        return gameManager.money >= Double(burger.unlockCost) && gameManager.canUnlock(burger)
    }

    private func isUnlocked(_ node: SkillNode) -> Bool {
        gameManager.burger(for: node.id)?.isUnlocked ?? false
    }

    private func tap(node: SkillNode) {
        guard let burger = gameManager.burger(for: node.id) else { return }

        selectedNode = node

        if burger.isUnlocked {
            popupMessage = "\(burger.name) ist bereits freigeschaltet."
        } else if !canAfford(node) {
            popupMessage = "Du hast nicht genug Geld, um \(burger.name) freizuschalten."
        } else {
            popupMessage = "Willst du \(burger.name) für \(burger.unlockCost) Euro freischalten?"
        }

        showPopup = true
    }

    private func confirmUpgrade() {
        guard let node = selectedNode,
              var burger = gameManager.burger(for: node.id),
              !burger.isUnlocked,
              canAfford(node) else { return }

        burger.isUnlocked = true
        gameManager.money -= Double(burger.unlockCost)

        if let index = gameManager.burgers.firstIndex(where: { $0.id == burger.id }) {
            gameManager.burgers[index] = burger
        }

        gameManager.saveToFirebase()
        selectedNode = nil
        showPopup = false
    }
}
