// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct NotchGestureStrings {
    let title: String
    let description: String
    let hint: String
}

extension FeatureStrings {
    static func notchGestures(_ language: AppLanguage) -> NotchGestureStrings {
        switch language {
        case .enUS: return NotchGestureStrings(
            title: "Dynamic Island Gestures",
            description: "Open and close the Dynamic Island with scrolling, and swipe to change pages.",
            hint: "Scroll down to open. Scroll up over the top row to close. Swipe left or right on any page to move between pages. Lists keep their own scrolling.")
        case .ptBR: return NotchGestureStrings(
            title: "Gestos do Dynamic Island",
            description: "Abra e feche o Dynamic Island com a rolagem e deslize para trocar de página.",
            hint: "Role para baixo para abrir. Role para cima sobre a faixa superior para fechar. Deslize para os lados em qualquer página para mudar de página. As listas mantêm a própria rolagem.")
        case .es: return NotchGestureStrings(
            title: "Gestos del Dynamic Island",
            description: "Abre y cierra el Dynamic Island al desplazarte y desliza para cambiar de página.",
            hint: "Desplázate hacia abajo para abrir. Hacia arriba sobre la fila superior para cerrar. Desliza a los lados en cualquier página para cambiar de página. Las listas conservan su desplazamiento.")
        case .sk: return NotchGestureStrings(
            title: "Gestá Dynamic Island",
            description: "Otvorte a zatvorte Dynamic Island posúvaním a potiahnutím zmeňte stránku.",
            hint: "Posunutím nadol otvoríte. Posunutím nahor nad horným riadkom zatvoríte. Potiahnutím doľava alebo doprava na ľubovoľnej stránke prejdete na susednú stránku. Zoznamy si zachovávajú vlastné posúvanie.")
        case .de: return NotchGestureStrings(
            title: "Dynamic Island-Gesten",
            description: "Öffne und schließe den Dynamic Island durch Scrollen und wechsle Seiten durch Wischen.",
            hint: "Scrolle zum Öffnen nach unten und über der oberen Zeile zum Schließen nach oben. Wische auf einer beliebigen Seite seitlich, um die Seite zu wechseln. Listen behalten ihr Scrollverhalten.")
        case .fr: return NotchGestureStrings(
            title: "Gestes du Dynamic Island",
            description: "Ouvrez et fermez le Dynamic Island par défilement et balayez pour changer de page.",
            hint: "Faites défiler vers le bas pour ouvrir, vers le haut sur la rangée supérieure pour fermer. Balayez latéralement sur n’importe quelle page pour changer de page. Les listes gardent leur défilement.")
        case .it: return NotchGestureStrings(
            title: "Gesti del Dynamic Island",
            description: "Apri e chiudi il Dynamic Island scorrendo e cambia pagina con un gesto laterale.",
            hint: "Scorri verso il basso per aprire e verso l’alto sulla riga superiore per chiudere. Scorri lateralmente su qualsiasi pagina per cambiare pagina. Le liste mantengono il loro scorrimento.")
        case .ru: return NotchGestureStrings(
            title: "Жесты для выреза",
            description: "Открывайте и закрывайте панель прокруткой, меняйте страницы смахиванием.",
            hint: "Прокрутите вниз для открытия и вверх над верхней строкой для закрытия. Смахните влево или вправо на любой странице, чтобы перейти на соседнюю страницу. Прокрутка списков работает как обычно.")
        case .tr: return NotchGestureStrings(
            title: "Çentik Hareketleri",
            description: "Kaydırarak çentiği açıp kapatın ve sayfaları değiştirin.",
            hint: "Açmak için aşağı kaydırın. Kapatmak için üst satırda yukarı kaydırın. Sayfalar arasında geçmek için herhangi bir sayfada yana kaydırın. Listeler kendi kaydırma davranışını korur.")
        case .ja: return NotchGestureStrings(
            title: "Dynamic Islandのジェスチャ",
            description: "スクロールでDynamic Islandを開閉し、スワイプでページを切り替えます。",
            hint: "下にスクロールすると開き、上部の行で上にスクロールすると閉じます。どのページでも左右にスワイプするとページが切り替わります。リストは通常どおりスクロールできます。")
        case .ko: return NotchGestureStrings(
            title: "Dynamic Island 제스처",
            description: "스크롤로 Dynamic Island를 열고 닫고, 옆으로 쓸어 페이지를 바꾸세요.",
            hint: "아래로 스크롤하면 열립니다. 상단 줄에서 위로 스크롤하면 닫힙니다. 어느 페이지에서든 좌우로 쓸면 페이지가 바뀝니다. 목록은 기존처럼 스크롤됩니다.")
        case .zhHans: return NotchGestureStrings(
            title: "Dynamic Island手势",
            description: "滚动以打开或关闭Dynamic Island，左右轻扫以切换页面。",
            hint: "向下滚动以打开，在顶部栏向上滚动以关闭。在任意页面上左右轻扫以切换页面。列表保持原有滚动方式。")
        case .zhTW: return NotchGestureStrings(
            title: "Dynamic Island手勢",
            description: "捲動以打開或關閉Dynamic Island，左右滑動以切換頁面。",
            hint: "向下捲動以打開，在頂部列向上捲動以關閉。在任何頁面上左右滑動以切換頁面。列表保留原有的捲動方式。")
        case .zhHK: return NotchGestureStrings(
            title: "Dynamic Island手勢",
            description: "捲動以開啟或關閉Dynamic Island，左右滑動以切換頁面。",
            hint: "向下捲動以開啟，在頂部列向上捲動以關閉。在任何頁面上左右滑動以切換頁面。列表保留原有的捲動方式。")
        case .uk: return NotchGestureStrings(
            title: "Жести Dynamic Island",
            description: "Відкривайте та закривайте Dynamic Island прокручуванням і змінюйте сторінки змахуванням.",
            hint: "Прокрутіть униз, щоб відкрити, і вгору над верхнім рядком, щоб закрити. Змахніть ліворуч або праворуч на будь-якій сторінці, щоб перейти на сусідню сторінку. Списки прокручуються як зазвичай.")
        }
    }
}
