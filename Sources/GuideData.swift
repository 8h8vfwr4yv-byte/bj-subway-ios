import SwiftUI

enum Tier: String, CaseIterable {
    case samePlatform = "同台换乘"
    case shortPassage = "短通道"
    case avoid = "避雷站"

    var header: String {
        switch self {
        case .samePlatform: return "TIER S · 最快"
        case .shortPassage: return "TIER A · 也很快"
        case .avoid: return "避雷 · 最费腿"
        }
    }

    var title: String {
        switch self {
        case .samePlatform: return "同台换乘"
        case .shortPassage: return "短通道换乘"
        case .avoid: return "赶时间别在这儿换"
        }
    }

    var intro: String {
        switch self {
        case .samePlatform:
            return "下车，横穿站台，上对面的车。不用上楼、不用找路。注意：多数同台站只有同方向是同台，反方向仍要经站厅绕行，下车前先看清方向牌。"
        case .shortPassage:
            return "不是同台，但通道短、路线直，两三分钟走完。老城区这几座 1 / 2 号线老站反而比很多新大站更快。"
        case .avoid:
            return "不是不能换，是通道长、扶梯多、高峰还限流。路线规划时能绕开就绕开——多坐一站，往往总时间反而更短。"
        }
    }

    var accent: Color {
        switch self {
        case .samePlatform: return Color(red: 0.04, green: 0.54, blue: 0.42)
        case .shortPassage: return Color(red: 0.00, green: 0.44, blue: 0.89)
        case .avoid: return Color(red: 0.79, green: 0.20, blue: 0.17)
        }
    }
}

struct Station: Identifiable {
    let id = UUID()
    let name: String
    let time: String
    let fromLines: [String]
    let toLines: [String]
    let desc: String
    let tag: String
    let tier: Tier
}

struct SpeedTier: Identifiable {
    let id = UUID()
    let rank: String
    let name: String
    let detail: String
    let time: String
}

struct Tip: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

enum LineColors {
    static func color(for line: String) -> Color {
        switch line {
        case "1号线", "八通线":
            return Color(red: 0.79, green: 0.20, blue: 0.17)
        case "2号线":
            return Color(red: 0.00, green: 0.29, blue: 0.55)
        case "4号线", "大兴线":
            return Color(red: 0.00, green: 0.61, blue: 0.55)
        case "5号线":
            return Color(red: 0.65, green: 0.13, blue: 0.49)
        case "7号线":
            return Color(red: 0.90, green: 0.78, blue: 0.10)
        case "8号线":
            return Color(red: 0.00, green: 0.60, blue: 0.42)
        case "9号线":
            return Color(red: 0.48, green: 0.70, blue: 0.09)
        case "10号线":
            return Color(red: 0.00, green: 0.61, blue: 0.75)
        case "13号线":
            return Color(red: 1.00, green: 0.70, blue: 0.25)
        case "昌平线":
            return Color(red: 0.85, green: 0.53, blue: 0.73)
        case "房山线":
            return Color(red: 0.88, green: 0.48, blue: 0.17)
        case "燕房线":
            return Color(red: 0.75, green: 0.35, blue: 0.12)
        case "亦庄线":
            return Color(red: 0.89, green: 0.00, blue: 0.47)
        case "首都机场线":
            return Color(red: 0.54, green: 0.52, blue: 0.66)
        default:
            return Color.gray
        }
    }

    static func textColor(for line: String) -> Color {
        if line == "7号线" || line == "13号线" {
            return Color.black
        }
        return Color.white
    }
}

enum GuideData {
    static let heroIntro = "北京地铁没有官方的“快速换乘”分类——真正最快的是同台换乘：下车走到站台对面就上另一条线，一分钟以内。全北京也就这么几座。这页把它们、短通道站、和最费腿的站一次列全。"

    static let otherStationsNote = "其余一百多座换乘站基本都是普通通道换乘：上站厅、走通道、再下站台，约 3–6 分钟——不算快，也不算坑，按导航的默认推荐走即可，不必特意绕。"

    static let timeNote = "文中分钟数是正常步速下的步行换乘时间（不含等车），高峰期人流会让通道站明显变慢，同台站受影响最小。换乘结构以车站实际布局为准；有具体出发站和到达站时，按“优先同台 → 次选短通道 → 避开长通道站”的顺序挑路线即可。"

    static let stations: [Station] = [
        Station(name: "国家图书馆", time: "≈ 1 分钟",
                fromLines: ["4号线", "大兴线"], toLines: ["9号线"],
                desc: "北京第一个同台换乘站。同方向跨站台直接换；反方向要上站厅再下，约 3 分钟。",
                tag: "同方向同台", tier: .samePlatform),
        Station(name: "北京西站", time: "≈ 1 分钟",
                fromLines: ["7号线"], toLines: ["9号线"],
                desc: "两条线同台衔接，去西站赶火车时最省心的一换。下车前确认方向，反方向需经站厅。",
                tag: "同方向同台", tier: .samePlatform),
        Station(name: "朱辛庄", time: "≈ 1 分钟",
                fromLines: ["8号线"], toLines: ["昌平线"],
                desc: "昌平进城换 8 号线的主力站，同台换乘不用跑。早高峰人多，提前挪到车门边。",
                tag: "同方向同台", tier: .samePlatform),
        Station(name: "郭公庄", time: "≈ 1 分钟",
                fromLines: ["9号线"], toLines: ["房山线"],
                desc: "房山线进城第一换，同台完成。两条线都是始发/终到方向时尤其顺。",
                tag: "同方向同台", tier: .samePlatform),
        Station(name: "阎村东", time: "≈ 1 分钟",
                fromLines: ["房山线"], toLines: ["燕房线"],
                desc: "燕房线唯一的换乘站，同台衔接。燕房线班次间隔较长，换之前先看一眼发车屏。",
                tag: "同台换乘", tier: .samePlatform),
        Station(name: "宋家庄", time: "≈ 2 分钟",
                fromLines: ["5号线"], toLines: ["亦庄线"],
                desc: "5 号线与亦庄线同层换乘，走几步就到，不用上下楼。换 10 号线则要走站厅，慢一些。",
                tag: "同层换乘", tier: .samePlatform),
        Station(name: "复兴门", time: "≈ 2–3 分钟",
                fromLines: ["1号线", "八通线"], toLines: ["2号线"],
                desc: "一条短通道直达，不绕路。西边进城换乘 2 号线的首选，比在西直门换省一大截。",
                tag: "短通道", tier: .shortPassage),
        Station(name: "建国门", time: "≈ 2–3 分钟",
                fromLines: ["1号线", "八通线"], toLines: ["2号线"],
                desc: "和复兴门同款的短通道布局，东边换 2 号线用它，别去东直门绕。",
                tag: "短通道", tier: .shortPassage),
        Station(name: "宣武门", time: "≈ 2–3 分钟",
                fromLines: ["2号线"], toLines: ["4号线", "大兴线"],
                desc: "换乘距离不远，通道直。高峰期人流大，但步行时间本身很短。",
                tag: "短距离", tier: .shortPassage),
        Station(name: "惠新西街南口", time: "≈ 2–3 分钟",
                fromLines: ["5号线"], toLines: ["10号线"],
                desc: "5 号线换 10 号线里最利落的一座，距离短、标识清楚，北边通勤常用。",
                tag: "短距离", tier: .shortPassage),
        Station(name: "西直门", time: "≈ 8–10 分钟",
                fromLines: ["2号线", "4号线"], toLines: ["13号线"],
                desc: "13 号线换 2 / 4 号线要走长通道加多部扶梯，北京换乘“长征”代表。13 号线进城可考虑在知春路换 10 号线或坐到东直门方向再想办法。",
                tag: "长通道 + 扶梯", tier: .avoid),
        Station(name: "国贸", time: "≈ 6–8 分钟",
                fromLines: ["1号线", "八通线"], toLines: ["10号线"],
                desc: "通道长加上 CBD 客流，高峰期还会限流分批放行。1 号线换 10 号线可改在双井换，人和路都少一截。",
                tag: "高峰限流", tier: .avoid),
        Station(name: "东直门", time: "≈ 10 分钟",
                fromLines: ["2号线", "13号线"], toLines: ["首都机场线"],
                desc: "机场线换普通线路要出闸再进闸，重新刷卡/刷码，还要走完整段枢纽。赶飞机时把这 10 分钟提前算进去。",
                tag: "出闸换乘", tier: .avoid),
    ]

    static let speedTiers: [SpeedTier] = [
        SpeedTier(rank: "第 1 档", name: "同台 / 同层", detail: "横穿站台或同层步行，不上下楼。", time: "≈ 1–2 分钟"),
        SpeedTier(rank: "第 2 档", name: "短通道", detail: "一条直通道连接两个站台，老站常见。", time: "≈ 2–3 分钟"),
        SpeedTier(rank: "第 3 档", name: "站厅 / 通道", detail: "上站厅再下站台，绝大多数站的常态。", time: "≈ 3–6 分钟"),
        SpeedTier(rank: "第 4 档", name: "长通道 / 出闸", detail: "长通道、多扶梯，或出闸重新进站。", time: "≈ 6–10 分钟"),
    ]

    static let tips: [Tip] = [
        Tip(title: "同台只认同方向",
            body: "同台换乘的“同台”只对同方向成立。下车前看对面站台的方向牌——如果对面是反方向，老实上站厅，别在站台上等错车。"),
        Tip(title: "多坐一站，少走五分钟",
            body: "西直门、国贸这类大站，换乘步行比多坐一站的时间还长。规划路线时优先选经过同台站、短通道站的走法，总时长往往更短。"),
        Tip(title: "高峰期避开国贸换乘",
            body: "早晚高峰国贸换乘通道限流，6–8 分钟是起步价。1 号线 ⇄ 10 号线改走双井，通常能省一半时间还不用挤。"),
        Tip(title: "机场线预留出闸时间",
            body: "首都机场线与普通线路在东直门、三元桥都是出闸换乘，要重新验票。赶飞机按多留 10 分钟算，别卡着点换。"),
    ]
}
