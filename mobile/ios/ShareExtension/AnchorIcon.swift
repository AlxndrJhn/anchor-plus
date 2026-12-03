// Generated from design/tokens by design/build. Do not edit by hand.
//
// Lucide icons, drawn on Lucide's 24 by 24 grid with a stroke of 2, as the
// app's icon font draws them.

import SwiftUI

enum AnchorIcon: CaseIterable {
    case hash
    case link
    case x
    case audioLines
    case loaderCircle

    var path: Path {
        var path = Path()
        switch self {
        case .hash:
            path.move(to: CGPoint(x: 4, y: 9))
            path.addLine(to: CGPoint(x: 20, y: 9))
            path.move(to: CGPoint(x: 4, y: 15))
            path.addLine(to: CGPoint(x: 20, y: 15))
            path.move(to: CGPoint(x: 10, y: 3))
            path.addLine(to: CGPoint(x: 8, y: 21))
            path.move(to: CGPoint(x: 16, y: 3))
            path.addLine(to: CGPoint(x: 14, y: 21))
        case .link:
            path.move(to: CGPoint(x: 11, y: 6))
            path.addLine(to: CGPoint(x: 12.5, y: 4.5))
            path.addCurve(to: CGPoint(x: 17.8418, y: 3.5356), control1: CGPoint(x: 13.9359, y: 3.1558), control2: CGPoint(x: 16.0265, y: 2.7784))
            path.addCurve(to: CGPoint(x: 20.915, y: 8.01), control1: CGPoint(x: 19.6571, y: 4.2928), control2: CGPoint(x: 20.8598, y: 6.0439))
            path.addCurve(to: CGPoint(x: 19.5, y: 11.5), control1: CGPoint(x: 20.9162, y: 9.3133), control2: CGPoint(x: 20.4085, y: 10.5655))
            path.addLine(to: CGPoint(x: 18, y: 13))
            path.move(to: CGPoint(x: 13, y: 18))
            path.addLine(to: CGPoint(x: 11.5, y: 19.5))
            path.addCurve(to: CGPoint(x: 6.1582, y: 20.4644), control1: CGPoint(x: 10.0641, y: 20.8442), control2: CGPoint(x: 7.9735, y: 21.2216))
            path.addCurve(to: CGPoint(x: 3.085, y: 15.99), control1: CGPoint(x: 4.3429, y: 19.7072), control2: CGPoint(x: 3.1402, y: 17.9561))
            path.addCurve(to: CGPoint(x: 4.5, y: 12.5), control1: CGPoint(x: 3.0838, y: 14.6867), control2: CGPoint(x: 3.5915, y: 13.4345))
            path.addLine(to: CGPoint(x: 6, y: 11))
            path.move(to: CGPoint(x: 9, y: 15))
            path.addLine(to: CGPoint(x: 15, y: 9))
        case .x:
            path.move(to: CGPoint(x: 18, y: 6))
            path.addLine(to: CGPoint(x: 6, y: 18))
            path.move(to: CGPoint(x: 6, y: 6))
            path.addLine(to: CGPoint(x: 18, y: 18))
        case .audioLines:
            path.move(to: CGPoint(x: 2, y: 10))
            path.addLine(to: CGPoint(x: 2, y: 13))
            path.move(to: CGPoint(x: 6, y: 6))
            path.addLine(to: CGPoint(x: 6, y: 17))
            path.move(to: CGPoint(x: 10, y: 3))
            path.addLine(to: CGPoint(x: 10, y: 21))
            path.move(to: CGPoint(x: 14, y: 8))
            path.addLine(to: CGPoint(x: 14, y: 15))
            path.move(to: CGPoint(x: 18, y: 5))
            path.addLine(to: CGPoint(x: 18, y: 18))
            path.move(to: CGPoint(x: 22, y: 10))
            path.addLine(to: CGPoint(x: 22, y: 13))
        case .loaderCircle:
            path.move(to: CGPoint(x: 21, y: 12))
            path.addCurve(to: CGPoint(x: 14.7809, y: 20.5592), control1: CGPoint(x: 20.9998, y: 15.899), control2: CGPoint(x: 18.4891, y: 19.3544))
            path.addCurve(to: CGPoint(x: 4.7188, y: 17.2895), control1: CGPoint(x: 11.0727, y: 21.7639), control2: CGPoint(x: 7.0105, y: 20.4439))
            path.addCurve(to: CGPoint(x: 4.7188, y: 6.7095), control1: CGPoint(x: 2.4271, y: 14.1351), control2: CGPoint(x: 2.4271, y: 9.8638))
            path.addCurve(to: CGPoint(x: 14.781, y: 3.44), control1: CGPoint(x: 7.0106, y: 3.5552), control2: CGPoint(x: 11.0728, y: 2.2352))
        }
        return path
    }
}
