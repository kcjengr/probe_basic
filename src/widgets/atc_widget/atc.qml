import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: rectangle
    visible: true
    width: widget_width
    height: widget_height
    color: bg_color
    opacity: 1

    // The platter is drawn, not loaded: a dark ring with the white label
    // disc inside it and one U shaped pocket on every tool angle. Any
    // pocket count works, and every tool circle is centred in its pocket
    // by construction, since both come from the same numbers.
    Canvas {
        id: atc_holder
        width: widget_width
        height: widget_height
        visible: true
        x: parent.width / 2 - width / 2
        y: parent.height / 2 - height / 2
        antialiasing: true
        z: 0
        rotation: rectangle.carousel_angle
        transformOrigin: Item.Center
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        // The U of one pocket of half-width r and fillet f, drawn along +x
        // and closed past the rim so it can be filled to cut the pocket out
        // of a platter layer: from the rim, round one fillet, down the wall
        // to the semicircular bottom and back up the other side.
        function pocketPath(ctx, r, f) {
            var R = platter_radius;
            // Fillet circle: tangent to the wall (centre f beyond it) and to
            // the rim from inside (centre R - f from the platter centre).
            var fx = Math.sqrt(Math.max(0, (R - f) * (R - f) - (r + f) * (r + f)));
            var fy = r + f;
            // where it touches the rim, and the angle of that point seen
            // from the fillet centre (the rim tangent is radial from the
            // platter centre through the fillet centre)
            var k = R / (R - f);
            var tx = fx * k, ty = fy * k;
            var a_rim = Math.atan2(fy, fx);           // 0 < a_rim < pi/2
            var out = (R + 6) / R;
            ctx.beginPath();
            ctx.moveTo(tx * out, -ty * out);
            ctx.lineTo(tx, -ty);
            // top fillet: from the rim tangent point round to the wall
            ctx.arc(fx, -fy, f, -a_rim, Math.PI / 2, false);
            ctx.lineTo(pocket_centre, -r);
            ctx.arc(pocket_centre, 0, r, -Math.PI / 2, Math.PI / 2, true);
            ctx.lineTo(fx, r);
            // bottom fillet: from the wall round to the rim tangent point
            ctx.arc(fx, fy, f, -Math.PI / 2, a_rim, false);
            ctx.lineTo(tx * out, ty * out);
            ctx.closePath();
        }

        // The shine on one fillet of a pocket of half-width r and fillet f
        // (side -1 the upper, +1 the lower), in colour c: solid along the
        // fillet itself, and carried on past both ends, along the rim on one
        // side and down the wall on the other, fading out over `ext`, so it
        // doesn't start and stop where the light band and roll do.
        function strokeShine(ctx, r, f, ext, side, c) {
            var R = platter_radius;
            var fx = Math.sqrt(Math.max(0, (R - f) * (R - f) - (r + f) * (r + f)));
            var fy = r + f;
            var a_rim = Math.atan2(fy, fx);
            var solid = Qt.rgba(c.r, c.g, c.b, 1);
            var clear = Qt.rgba(c.r, c.g, c.b, 0);

            // along the rim, away from the pocket, fading in towards the fillet
            var dphi = ext / R;
            var g = ctx.createLinearGradient(R * Math.cos(a_rim + dphi), side * R * Math.sin(a_rim + dphi),
                                             R * Math.cos(a_rim), side * R * Math.sin(a_rim));
            g.addColorStop(0, clear);
            g.addColorStop(1, solid);
            ctx.strokeStyle = g;
            ctx.beginPath();
            if (side < 0)
                ctx.arc(0, 0, R, -(a_rim + dphi), -a_rim, false);
            else
                ctx.arc(0, 0, R, a_rim, a_rim + dphi, false);
            ctx.stroke();

            // the fillet
            ctx.strokeStyle = solid;
            ctx.beginPath();
            if (side < 0)
                ctx.arc(fx, -fy, f, -a_rim, Math.PI / 2, false);
            else
                ctx.arc(fx, fy, f, -Math.PI / 2, a_rim, false);
            ctx.stroke();

            // down the wall towards the pocket bottom, fading out
            g = ctx.createLinearGradient(fx, side * r, fx - ext, side * r);
            g.addColorStop(0, solid);
            g.addColorStop(1, clear);
            ctx.strokeStyle = g;
            ctx.beginPath();
            ctx.moveTo(fx, side * r);
            ctx.lineTo(fx - ext, side * r);
            ctx.stroke();
        }

        // One platter layer: a full disc of `color` wherever nothing has
        // been drawn yet, with this layer's pockets cut out of it. Layers
        // are painted top down, so each shows only through the pockets of
        // the layers above it.
        function platterLayer(ctx, color, r, f) {
            var step = 2 * Math.PI / pocket_slots;
            ctx.globalCompositeOperation = "destination-over";
            ctx.beginPath();
            ctx.arc(0, 0, platter_radius, 0, 2 * Math.PI);
            ctx.fillStyle = color;
            ctx.fill();
            ctx.globalCompositeOperation = "destination-out";
            for (var i = 0; i < pocket_slots; i++) {
                ctx.save();
                ctx.rotate(-i * step);
                pocketPath(ctx, r, f);
                ctx.fill();
                ctx.restore();
            }
            ctx.globalCompositeOperation = "source-over";
        }

        // Fillet radius for an inner layer whose pocket is `inset` narrower
        // than the dark one, chosen so its fillet touches the rim at the
        // same point as the dark fillet: the band between them then thins
        // to nothing exactly there, with the dark fillet forming the edge.
        function innerFillet(inset) {
            var R = platter_radius, f = pocket_fillet_radius, rd = dark_pocket_radius;
            return f + inset * (R - f) / (R + rd);
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            if (pocket_slots <= 0)
                return;

            ctx.save();
            ctx.translate(width / 2, height / 2);
            var band = edge_band * widget_width / 500;
            var roll = edge_roll * widget_width / 500;

            // The platter as the artwork was built: three layers, painted
            // top down. The dark one on top, its pockets the widest and its
            // fillets forming the outer edge; the mid-tone roll under it,
            // showing as a thin line around each pocket; the light layer
            // under that, showing as the band inside. Pockets are on the
            // tool angles: index 0 on the right, then counter-clockwise.
            var rd = dark_pocket_radius;
            platterLayer(ctx, platter_color, rd, pocket_fillet_radius);

            // The shine on the dark: a light edge on the dark fillets, the
            // rounded corners where each pocket meets the rim, fading out a
            // little way past both ends. Strokes centred on the edge, drawn
            // "source-atop" so only the half landing on the dark is painted.
            var shine = edge_shine * widget_width / 500;
            var ext = shine_extend * widget_width / 500;
            var step = 2 * Math.PI / pocket_slots;
            ctx.globalCompositeOperation = "source-atop";
            for (var s = 0; s < shine_colors.length; s++) {
                var c = Qt.darker(shine_colors[s], 1.0);
                ctx.lineWidth = 2 * shine * (shine_colors.length - s) / shine_colors.length;
                for (var i = 0; i < pocket_slots; i++) {
                    ctx.save();
                    ctx.rotate(-i * step);
                    // its own fillet, a little larger than the dark one, so it
                    // doesn't simply trace the edge
                    var fs = pocket_fillet_radius + shine_fillet_grow * widget_width / 500;
                    strokeShine(ctx, rd, fs, ext, -1, c);
                    strokeShine(ctx, rd, fs, ext, 1, c);
                    ctx.restore();
                }
            }
            ctx.globalCompositeOperation = "source-over";
            platterLayer(ctx, roll_color, rd - roll, innerFillet(roll));
            // the light layer's corner is set directly (tighter than exact
            // tangency, so the band ends with a small flat at the rim)
            platterLayer(ctx, edge_color, rd - roll - band, light_fillet * widget_width / 500);

            // label disc, plain, meeting the dark platter directly
            ctx.beginPath();
            ctx.arc(0, 0, disc_radius, 0, 2 * Math.PI);
            ctx.fillStyle = disc_color;
            ctx.fill();

            ctx.restore();
        }

        NumberAnimation {
            id: atc_anim
            target: rectangle
            property: "carousel_angle"
            duration: anim_duration
            easing.type: Easing.Linear
            running: false
        }

        Repeater {
            id: pocket_slot
            model: pocket_slots
            rotation: 0

            delegate: Item {

                id: pocket_item

                height: atc_holder.height/2
                transformOrigin: Item.Bottom
                rotation: -index * 360/pocket_slots - 90
                x: atc_holder.width/2
                y: 0

                property string pocket_num: index+1
                property alias pocketRect: pocket_rectangle
                property alias pocketLabel: pocket_text

                Rectangle {
                    id: pocket_rectangle

                    height: pocket_diam
                    width: pocket_diam
//                    radius: tool_diam/2
                    color: "transparent"
//                    border.color: "black"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: pocket_position
                    border.width: 0
                    rotation: 360/pocket_slots * index + 90


                    Text {
                        id: pocket_text
                        text: "P" + pocket_item.pocket_num
                        color: "black"
                        font.family: "Probe Basic Bebas Mono"
                        font.bold: false
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: pocket_font
                        x: parent.width / 2 - width / 2
                        y: parent.height / 2 - height / 2
                        rotation: -rectangle.carousel_angle
                    }
                }
            }
        }

        Repeater {
            id: tool_slot
            model: pocket_slots
            rotation: 0

            delegate: Item {

                id: tool_item
                height: atc_holder.height/2
                transformOrigin: Item.Bottom
                rotation: -index * 360/pocket_slots + 90
                x: atc_holder.width/2
                y: 0

                state: "visible"

                property int tool_num: index+1
                property alias toolRect: tool_rectangle
                property alias toolLabel: tool_text

                Rectangle {
                    id: tool_rectangle

                    height: tool_diam
                    width: tool_diam
                    radius: tool_diam/2
                    color: "white"
                    // dark enough to read against the light edge band around the pocket
                    border.color: "#606060"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: tool_inset
                    border.width: 2
                    rotation: 360/pocket_slots * index - 90

                    Text {
                        id: tool_text
                        text: tool_item.tool_num   // no T prefix, same as the rack
                        font.family: "Probe Basic Bebas Mono"
                        font.bold: false
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        // one size for the whole carousel (see applyLayout);
                        // a number too long for its circle shrinks on its own
                        font.pixelSize: tool_text_size
                        width: tool_diam * tool_text_fill
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 8
                        x: parent.width / 2 - width / 2
                        y: parent.height / 2 - height / 2
                        rotation: -rectangle.carousel_angle
                    }
                }

                states: [
                    State {
                        name: "hidden"
                        PropertyChanges { target: tool_slot.itemAt(index); visible: false}
                    },
                    State {
                        name: "visible"
                        PropertyChanges { target: tool_slot.itemAt(index); visible: true}
                    }
                ]
            }
        }
    }


    Text {
        id: msg_text
        width: 206
        height: 91
        x: parent.width/2 - width/2
        y: parent.height/2 - height/2
        text: qsTr("UN REFERENCED")
        visible: true
        font.capitalization: Font.AllUppercase
        font.pixelSize: 36
        font.family: "Probe Basic Bebas Mono"
        fontSizeMode: Text.Fit
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter

        Behavior on text {
            // FadeAnimation was Qt5-only; use a fade-out/in sequence for Qt6
            SequentialAnimation {
                NumberAnimation { target: msg_text; property: "opacity"; to: 0; duration: 150; easing.type: Easing.InOutQuad }
                PropertyAction  { target: msg_text; property: "text" }
                NumberAnimation { target: msg_text; property: "opacity"; to: 1; duration: 150; easing.type: Easing.InOutQuad }
            }
        }
    }


    // Text: every count uses these sizes, and a size comes down only when
    // it will not fit (see applyLayout). The pocket labels sit label_inset
    // in from the edge of the white disc, so they follow the disc as it
    // grows with the pocket count. All px at the 500 px widget.
    property real label_font_max: 20
    property real tool_font_max: 21
    property real label_inset: 21    // disc edge to the centre of the pocket labels
    property real label_gap: 6       // least space between two neighbouring labels
    property real tool_text_fill: 0.8 // share of the circle a 3 digit tool number may take

    // Width of one character of the (monospaced) label font, per px of size.
    TextMetrics {
        id: char_metrics
        font.family: "Probe Basic Bebas Mono"
        font.pixelSize: 100
        text: "0"
    }
    readonly property real char_width: char_metrics.advanceWidth / 100

    // Platter proportions, in px at the 500 px widget (scaled with it).
    property real pocket_width: 57   // pocket opening when the pocket count leaves room for it
    property real tool_trim: 0       // tool circle diameter below the dark pocket's
    property real rim_inset: 2       // platter edge inside the widget edge
    property real pocket_clearance: 1 // pocket radius beyond the tool circle's
    property real pocket_wall: 12    // least material between two pockets: room for both bands plus a gap
    property real pocket_floor: 6    // material between a pocket bottom and the disc
    property real pocket_fillet: 10  // rounding of the dark corners where a pocket meets the rim
    property real light_fillet: 13   // rounding of the light band's corner; about 4.5 above pocket_fillet
                                     // the band runs out to nothing at the rim, below that it ends in a sliver

    // Colours and the stepped edge, sampled from the artwork this replaces:
    // from a pocket outward, a light band then a thin mid-tone line before
    // the dark (px at the 500 px widget).
    property color platter_color: "#434343"   // rgb(67,67,67); alternative: "#4e4f54", the lathe UI's slate
    property color edge_color: "#f3ece5"
    property color roll_color: "#727070"
    property color disc_color: "#f8f8f8"
    property real edge_band: 4
    property real edge_roll: 1.5
    // The shine on the dark fillets: width in px, and its tones from the
    // inside out (one tone at 1 px).
    property real edge_shine: 1
    property real shine_extend: 8    // how far the shine carries on past each end of the fillet, fading out
    property real shine_fillet_grow: 1 // the shine's fillet radius above the dark fillet's
    property var shine_colors: ["#a8a4a0"]

    // Geometry set by applyLayout(), read by the drawing and the items.
    property real platter_radius: 248
    property real pocket_centre: 214
    property real pocket_radius: 33        // the light layer's pocket, where the tool sits
    property real dark_pocket_radius: 40   // the dark layer's pocket: light band and roll wider
    property real pocket_fillet_radius: 6  // the dark layer's fillet
    property real disc_radius: 168

    // Sizes derive from the widget width and the pocket count, so one rule
    // serves the first draw, a resize and a pocket count change. The pocket
    // labels sit on a ring on the far side of the centre from where their
    // item points (pocket_position is measured from the rim, past the
    // centre), which is what puts P1 beside T1.
    function applyLayout() {
        if (pocket_slots <= 0)
            return;
        var radius = widget_width / 2;
        var scale = widget_width / 500;
        var pitch = Math.sin(Math.PI / pocket_slots);
        platter_radius = radius - rim_inset * scale;

        // Pockets: the light layer's opening is pocket_width wide; the dark
        // layer's is wider by the roll and the band on each side, and each
        // dark pocket must leave pocket_wall of platter to the next. The
        // dark opening's outer end sits on the platter edge, so its centre
        // radius is platter_radius - w/2, and the chord between neighbours
        // there must hold w + wall.
        var edge = (pocket_clearance + edge_band + edge_roll) * scale;
        var wall = pocket_wall * scale;
        var fit = (2 * platter_radius * pitch - wall) / (1 + pitch) - 2 * edge;
        var opening = Math.min(pocket_width * scale, fit);
        pocket_radius = opening / 2 + pocket_clearance * scale;
        dark_pocket_radius = pocket_radius + (edge_band + edge_roll) * scale;
        pocket_centre = platter_radius - dark_pocket_radius;
        disc_radius = pocket_centre - dark_pocket_radius - pocket_floor * scale;

        // Tool circle: the dark pocket's size less tool_trim, so it sits on
        // top of the light band and the roll, just inside the dark edge.
        tool_diam = 2 * dark_pocket_radius - tool_trim * scale;
        tool_inset = radius - pocket_centre - tool_diam / 2;
        // Dark fillets no larger than half the material left between two
        // pockets at the rim, so on tight counts the tip between them is
        // simply round.
        var rim_material = 2 * platter_radius * pitch - 2 * dark_pocket_radius;
        pocket_fillet_radius = Math.max(0, Math.min(pocket_fillet * scale, rim_material / 2));

        // Pocket labels: a ring label_inset in from the disc edge. `ring` is
        // the radius of the label centres; each label is centred in a
        // pocket_diam box whose near edge sits pocket_position past the rim,
        // so the box starts half a box short of the ring.
        var ring = disc_radius - label_inset * scale;
        pocket_position = radius + ring - pocket_diam / 2;
        // Their size: label_font_max, unless the widest label for this count
        // ("P8", "P32") and label_gap no longer fit between two neighbours.
        var label_chars = 1 + String(pocket_slots).length;
        var spacing = 2 * Math.PI * ring / pocket_slots;
        var label_fit = (spacing - label_gap * scale) / (label_chars * char_width);
        pocket_font = Math.max(8, Math.floor(Math.min(label_font_max * scale, label_fit)));

        // Tool numbers: tool_font_max, unless a 3 digit number would take
        // more than tool_text_fill of the circle. (A longer number is shrunk
        // on its own by the Text, so the rest of the carousel stays even.)
        var tool_fit = tool_text_fill * tool_diam / (3 * char_width);
        tool_text_size = Math.max(8, Math.floor(Math.min(tool_font_max * scale, tool_fit)));

        atc_holder.requestPaint();
    }

    function rotate_atc(anim, duration, from, to) {

        anim.duration = duration;
        anim.from = from;
        anim.to = to;
        anim.restart();
    }

    // carousel size
    property int widget_width: 500
    property int widget_height: 500

    // color properties
    property color bg_color: "grey"

    // Animation Properties
    property real carousel_angle: 0;
    property real anim_to: 0;
    property int anim_duration: 0;

    // Carousel Properties
    // Set by onAtcInitSig from parameter #3973; nothing is drawn until then.
    property int pocket_slots: 0;

    property int pocket_position: 100;
    property int pocket_diam: 32;
    property int pocket_font: 20;
    property int tool_text_size: 21;
    property int tool_diam: 70;
    property real tool_inset: 4;   // tool circle's distance in from the rim

    property int prev_pocket: 1;

    property int rotation_duration: 100;


    // Turns add up from where the last one ends, so one that starts while the
    // drawing is still moving does not leave it between two pockets.
    function rotate(steps, direction) {
        if (pocket_slots <= 0)
            return;
        if (direction !== 1 && direction !== -1)
            return;
        turn_to(anim_to + direction * steps * 360 / pocket_slots, steps);
    }

    // Pocket 1 is in front at angle 0
    function show_pocket(pocket) {
        if (pocket_slots <= 0)
            return;
        var step_angle = 360 / pocket_slots;
        var turn = ((pocket - 1) * step_angle - anim_to) % 360;
        if (turn > 180)
            turn -= 360;
        else if (turn < -180)
            turn += 360;
        if (Math.abs(turn) < step_angle / 100)
            return;
        turn_to(anim_to + turn, turn / step_angle);
    }

    function turn_to(angle, steps) {
        anim_to = angle;
        anim_duration = Math.max(1, rotation_duration * Math.abs(steps));

        rotate_atc(atc_anim, anim_duration, rectangle.carousel_angle, anim_to);
    }

    Connections {
        target: atc_spiner;

        function onAtcInitSig(pockets, step_duration) {
            rotation_duration = step_duration;
            carousel_angle = 0;
            anim_to = 0;

            pocket_slots = pockets;
            applyLayout();
        }

        // Step time changed on the ATC setup page: only the pace changes,
        // the carousel keeps its current angle.
        function onStepTimeSig(step_duration) {
            rotation_duration = step_duration;
        }

        function onResizeSig(width, height) {
            widget_width = width;
            widget_height = height;
            applyLayout();
        }
        function onBgColorSig(color) {
            bg_color = color;
        }

        function onHideToolSig(pocket) {
            var item = tool_slot.itemAt(pocket - 1);
            if (!item) {
                return;
            }
            item.state = "hidden";
        }

        function onShowToolSig(pocket, tool_num) {
            var item = tool_slot.itemAt(pocket - 1);
            if (!item) {
                return;
            }
            item.tool_num = tool_num;
            item.state = "visible";
        }

        function onHighlightPocketSig(pocket, highlight) {
            var item = tool_slot.itemAt(pocket - 1);
            if (!item) {
                return;
            }

            item.toolRect.color = highlight ? "#8381ff" : "white";
            item.toolRect.border.color = "#606060";
            item.toolLabel.color = highlight ? "white" : "black";
        }

        function onRotateSig(steps, direction) {
            rotate(steps, direction);
        }

        function onShowPocketSig(pocket) {
            show_pocket(pocket);
        }

        function onHomeMsgSig(message) {
            msg_text.text = message;
        }
    }
}
