import SwiftUI

private typealias P = CGPoint
private func pt(_ x: Double, _ y: Double) -> P { P(x: x, y: y) }

private let shade = Color(red: 0.84, green: 0.82, blue: 0.72)
private let gold = Color(red: 0.86, green: 0.51, blue: 0.13)
private let bell = Color(red: 0.48, green: 0.24, blue: 0.13)

// Each part has its own origin so a wing can swing without twisting the body.
private struct Pen {
    var ctx: GraphicsContext

    func at(_ x: Double, _ y: Double, angle: Double = 0, mirror: Double = 1) -> Pen {
        var p = self
        p.ctx.translateBy(x: x, y: y)
        p.ctx.rotate(by: .degrees(angle))
        p.ctx.scaleBy(x: mirror, y: 1)
        return p
    }

    func ink(_ path: Path, _ color: Color = Ink.night, _ weight: Double = 2.8) {
        ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
    }

    func fill(_ path: Path, _ color: Color, outline: Bool = true) {
        ctx.fill(path, with: .color(color))
        if outline { ink(path) }
    }

    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ color: Color, outline: Bool = true) {
        fill(Path(ellipseIn: CGRect(x: x-rx, y: y-ry, width: 2*rx, height: 2*ry)), color, outline: outline)
    }

    func line(_ a: P, _ b: P, color: Color = Ink.night, weight: Double = 2.4) {
        var path = Path()
        path.move(to: a)
        path.addLine(to: b)
        ink(path, color, weight)
    }

    func foot(stride: Double, lift: Double, facing: Double, far: Bool) {
        let ankle = pt(stride, 24 - lift)
        var leg = Path()
        leg.move(to: .zero)
        leg.addQuadCurve(to: ankle, control: pt(stride * 0.28 - 3, 12))
        ink(leg, Ink.night, 8)
        ink(leg, far ? gold : Ink.orange, 4)
        let shoe = at(ankle.x, ankle.y, angle: -lift * 0.85)
        var web = Path()
        web.move(to: pt(-4,-2))
        web.addQuadCurve(to: pt(11 + 12*facing,1), control: pt(8,-6))
        web.addQuadCurve(to: pt(16 + 6*facing,5), control: pt(27 + 4*facing,6))
        web.addLine(to: pt(10,4))
        web.addQuadCurve(to: pt(6,8), control: pt(15,10))
        web.addLine(to: pt(0,5))
        web.addQuadCurve(to: pt(-6,4), control: pt(-15,8))
        web.closeSubpath()
        shoe.fill(web, far ? gold : Ink.orange)
    }

    func wing(length: Double, far: Bool) {
        // Draw to the right. The opposite shoulder mirrors this local drawing.
        let l = length
        var fan = Path()
        fan.move(to: pt(-4,-6))
        fan.addQuadCurve(to: pt(l,-17), control: pt(18,-12))
        fan.addQuadCurve(to: pt(l-9,-3), control: pt(l+5,-13))
        fan.addQuadCurve(to: pt(l+1,-4), control: pt(l-2,-4))
        fan.addQuadCurve(to: pt(l-15,9), control: pt(l+2,2))
        fan.addLine(to: pt(l-8,8))
        fan.addQuadCurve(to: pt(12,18), control: pt(l-12,20))
        fan.addQuadCurve(to: pt(-4,-6), control: pt(-9,18))
        fan.closeSubpath()
        fill(fan, far ? shade : Ink.cream)
        for i in 0..<2 {
            var quill = Path()
            quill.move(to: pt(10 + Double(i)*5, 6 + Double(i)*4))
            quill.addQuadCurve(to: pt(l-12, -9 + Double(i)*6), control: pt(l*0.68, 3 + Double(i)*4))
            ink(quill, far ? Ink.night.opacity(0.5) : shade, 2.3)
        }
    }

    func hat(tilt: Double, hop: Double) {
        let p = at(0, -hop, angle: tilt)
        var cone = Path()
        cone.move(to: pt(-18,1))
        cone.addLine(to: pt(-4,-37))
        cone.addLine(to: pt(17,0))
        cone.addQuadCurve(to: pt(-18,1), control: pt(0,7))
        cone.closeSubpath()
        p.fill(cone, Ink.pink)
        var stripes = p
        stripes.ctx.clip(to: cone)
        for y in [-7.0,-20.0] { stripes.line(pt(-20,y+7), pt(18,y-6), color: Ink.orange, weight: 5) }
        p.ink(cone)
        p.oval(-4,-37,5.3,5.3,Ink.yellow)
    }

    func horn(front: Double, blast: Double) {
        let length = 61 * (1-front) + 22 * front
        let radius = 15 + 6 * front + 6 * blast
        let rim = 3 + 13 * front + 5 * blast
        var loop = Path()
        loop.move(to: pt(5,2))
        loop.addCurve(to: pt(length*0.83,1), control1: pt(-2,26), control2: pt(length*1.1,31))
        ink(loop, Ink.night, 8)
        ink(loop, gold, 3.8)
        var tube = Path()
        tube.move(to: pt(0,-2))
        tube.addQuadCurve(to: pt(length,-radius), control: pt(length*0.8,-1))
        tube.addLine(to: pt(length,radius))
        tube.addQuadCurve(to: pt(0,3), control: pt(length*0.67,4))
        tube.closeSubpath()
        fill(tube, Ink.yellow)
        oval(length,0,rim,radius,gold)
        oval(length+0.3,0,max(1,rim-3.5),radius-4,bell,outline: false)
        line(pt(length-rim*0.68,-radius*0.55), pt(length-rim*0.38,-radius*0.80), color: Ink.cream, weight: 1.5)
        oval(length-rim*0.23,radius*0.22,max(1,rim*0.34),radius*0.33,Ink.night,outline: false)
        line(pt(3,-3),pt(4,4),weight: 3)
    }

    func note(scale: Double, flag: Bool) {
        var p = self
        p.ctx.scaleBy(x: scale, y: scale)
        p.oval(-3,0,5.7,3.8,Ink.pink)
        p.line(pt(2,-1), pt(2,-20), weight: 3.2)
        if flag {
            var curl = Path()
            curl.move(to: pt(2,-20))
            curl.addQuadCurve(to: pt(10,-10), control: pt(14,-18))
            p.ink(curl, Ink.night, 3.5)
        } else {
            p.line(pt(2,-20), pt(14,-23), weight: 4)
            p.line(pt(14,-23), pt(14,-4), weight: 3.2)
            p.oval(10,-3,5.2,3.5,Ink.yellow)
        }
    }
}

struct Herald: View {
    var frame = 0

    var body: some View {
        Canvas { context, size in
            var g = context
            let scale = min(size.width / Gait.drawingWidth, size.height / 248)
            g.translateBy(x: (size.width-Gait.drawingWidth*scale)/2, y: (size.height-248*scale)/2)
            g.scaleBy(x: scale, y: scale)
            draw(Pen(ctx: g))
        }.accessibilityHidden(true)
    }

    private func draw(_ stage: Pen) {
        let walking = frame < 12
        let step = walking ? Double(frame) * 2 * .pi / 12 : 0
        let turn = min(1, max(0, Double(frame-11) / 8))
        let yaw = turn*turn*(3-2*turn) * .pi/2
        let front = sin(yaw), side = cos(yaw)
        let beat = frame >= 20 ? (frame-20) % 8 : 0
        let second = frame >= 28
        let puff = [0.0, -0.22, 0.72, 1, 0.88, 0.63, 0.27, 0.0][beat]
        let blast = max(0,puff)
        let lag = [0.0,-0.05,0.12,0.66,1,0.85,0.36,0.06][beat]
        let bounce = walking ? 3.2 * abs(sin(step)) : 0
        let cx = 153.0, cy = 167 - bounce + puff*1.6
        let hx = cx + 48*side + 2.8*sin(step), hy = 87 - bounce + 4*puff
        for sign in [1.0, -1.0] {
            let foot = Gait.foot(frame: walking ? frame : 0, far: sign == 1)
            // Pivot with one short step per foot. Start from the last march contact.
            let pivot = min(1, max(0, (Double(frame-12) - (sign < 0 ? 3 : 0)) / 4))
            let ankleX = walking ? sign*6 + foot.offset : sign*(30 - 13*pivot)
            let hipX = sign*(6*side + 17*front)
            let lift = walking ? foot.lift : 8*sin(.pi*pivot)
            let mirror = sign < 0 && front > 0.75 ? -1.0 : 1.0
            let leg = stage.at(cx + hipX,197 + sign*2*side, mirror: mirror)
            leg.foot(stride: (ankleX-hipX)*mirror, lift: lift, facing: side, far: sign == 1)
        }
        let body = stage.at(cx, cy)
        let farSpan = -27*side + 28*front
        let wingBeat = 22*sin(step - 0.6) * (walking ? 1 : 0) + blast*(second ? 54 : 39)
        body.at(farSpan,-10,angle: 43-82*side-wingBeat)
            .wing(length: 52, far: true)
        var tail = Path()
        tail.move(to: pt(cx-29,cy+11))
        tail.addQuadCurve(to: pt(cx-65*side-16,cy-27), control: pt(cx-60*side-12,cy+4))
        tail.addLine(to: pt(cx-54*side-13,cy-21))
        tail.addLine(to: pt(cx-61*side-12,cy-34))
        tail.addQuadCurve(to: pt(cx-14,cy-18), control: pt(cx-32,cy-22))
        tail.closeSubpath()
        var neck = Path()
        neck.move(to: pt(cx-25+8*side,cy-20))
        neck.addQuadCurve(to: pt(hx-13,hy+11), control: pt(hx-15,cy-28))
        neck.addLine(to: pt(hx+14,hy+12))
        neck.addQuadCurve(to: pt(cx+37+8*side,cy-4), control: pt(hx+12,cy-39))
        neck.addQuadCurve(to: pt(cx-25+8*side,cy-20), control: pt(cx+9,cy+18))
        neck.closeSubpath()
        let bellyWidth = 53-12*front, bellyHeight = 37+3*front
        let cheek = 22+3*front+blast*3, crown = 21-2*blast
        let belly = Path(ellipseIn: CGRect(x: cx-bellyWidth, y: cy-bellyHeight, width: 2*bellyWidth, height: 2*bellyHeight))
        let skull = Path(ellipseIn: CGRect(x: hx-cheek, y: hy-crown, width: 2*cheek, height: 2*crown))
        stage.fill(belly.union(tail).union(neck).union(skull),Ink.cream)
        body.at(-12*side-30*front,-7,angle: -30*front + wingBeat - 9*side,mirror: -1)
            .wing(length: 53+3*front, far: false)
        let collar = stage.at(hx-2*side,hy+35,angle: 8*side)
        var silk = Path()
        silk.addLines([pt(-13,-3),pt(-34,3),pt(-27,7),pt(-34,13),pt(-9,7),pt(13,3),pt(13,-3)])
        silk.closeSubpath()
        collar.fill(silk,Ink.orange)
        collar.oval(-11,2,4,4,Ink.pink)
        let head = stage.at(hx,hy)
        if blast > 0 {
            for sign in [-1.0,1.0] {
                head.oval(sign*(17+3*blast),4,2+2*blast,2,Ink.pink,outline: false)
            }
        }
        head.hat(tilt: -13*side + 10*sin(step-0.7)*(walking ? 1 : 0) + 9*sin(turn * .pi*2) + (second ? -20 : 19)*lag,
                 hop: 19 + (second ? 10 : 7)*lag)
        for sign in [-1.0,1.0] {
            if sign == -1 && front < 0.22 { continue }
            let x = 10*side + sign*10*front
            let eye = head.at(x, -4)
            let height = 4.5-2.7*blast
            eye.oval(0,0,2.7,height,Ink.night,outline: false)
            eye.oval(0.6,-1.0,0.8,0.8,.white,outline: false)
            eye.line(pt(-3,-8-lag),pt(2,-9+lag),weight: 1.8)
        }
        let beak = head.at(18*side,5)
        var bill = Path()
        bill.move(to: pt(-8,0))
        bill.addQuadCurve(to: pt(10+9*side,3), control: pt(4,-3))
        bill.addQuadCurve(to: pt(2,12), control: pt(13+9*side,10))
        bill.addQuadCurve(to: pt(-8,0), control: pt(-8,10))
        bill.closeSubpath()
        beak.fill(bill,Ink.orange)
        head.at(26*side+2*front,10+3*front,angle: -16*side+29*front-6*puff).horn(front: front, blast: blast)
        if beat >= 2 && frame >= 20 {
            let spread = Double(beat-2)
            let direction = second ? -1.0 : 1.0
            let note = stage.at(hx + direction*(49+spread*3.5),hy + 4-spread*3.3,angle: direction*(11+spread))
            note.note(scale: 0.62+0.09*spread, flag: !second)
        }
    }
}
