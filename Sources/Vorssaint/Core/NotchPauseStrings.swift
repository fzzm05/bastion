// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Strings for pausing the island and keeping videos off it. Same contract
/// as the other FeatureStrings structs: one value per language, all here.
struct NotchPauseStrings {
    let pause: String
    let pauseForHour: String
    let pauseUntilResumed: String
    let resume: String
    let hideVideos: String
    let hideVideosHint: String
}

extension FeatureStrings {
    static func notchPause(_ language: AppLanguage) -> NotchPauseStrings {
        switch language {
        case .enUS: return NotchPauseStrings(
            pause: "Pause Island",
            pauseForHour: "For 1 Hour",
            pauseUntilResumed: "Until I Turn It Back On",
            resume: "Resume Island",
            hideVideos: "Keep videos off the closed island",
            hideVideosHint: "A video in a browser or video player doesn't show its title, thumbnail or bars beside the camera. Music still shows, and the open player still controls the video.")
        case .ptBR: return NotchPauseStrings(
            pause: "Pausar Ilha",
            pauseForHour: "Por 1 hora",
            pauseUntilResumed: "Até eu reativar",
            resume: "Retomar Ilha",
            hideVideos: "Não mostrar vídeos na ilha fechada",
            hideVideosHint: "Um vídeo num navegador ou player de vídeo não mostra título, miniatura nem barras ao lado da câmera. A música continua aparecendo, e o player aberto ainda controla o vídeo.")
        case .tr: return NotchPauseStrings(
            pause: "Adayı Duraklat",
            pauseForHour: "1 Saatliğine",
            pauseUntilResumed: "Tekrar Açana Kadar",
            resume: "Adayı Sürdür",
            hideVideos: "Kapalı adada videoları gösterme",
            hideVideosHint: "Tarayıcıda veya video oynatıcıda oynayan bir video, kameranın yanında başlığını, küçük resmini ya da çubuklarını göstermez. Müzik görünmeye devam eder ve açık oynatıcı videoyu yine denetler.")
        case .ru: return NotchPauseStrings(
            pause: "Приостановить остров",
            pauseForHour: "На 1 час",
            pauseUntilResumed: "Пока не включу снова",
            resume: "Возобновить остров",
            hideVideos: "Не показывать видео в закрытом острове",
            hideVideosHint: "Видео в браузере или видеоплеере не показывает название, миниатюру и полоски рядом с камерой. Музыка по-прежнему отображается, а открытый плеер всё так же управляет видео.")
        case .es: return NotchPauseStrings(
            pause: "Pausar Isla",
            pauseForHour: "Durante 1 hora",
            pauseUntilResumed: "Hasta que la reactive",
            resume: "Reanudar Isla",
            hideVideos: "No mostrar vídeos en la isla cerrada",
            hideVideosHint: "Un vídeo en un navegador o reproductor de vídeo no muestra su título, miniatura ni barras junto a la cámara. La música se sigue mostrando y el reproductor abierto sigue controlando el vídeo.")
        case .sk: return NotchPauseStrings(
            pause: "Pozastaviť ostrov",
            pauseForHour: "Na 1 hodinu",
            pauseUntilResumed: "Kým ho znova nezapnem",
            resume: "Obnoviť ostrov",
            hideVideos: "Nezobrazovať videá v zatvorenom ostrove",
            hideVideosHint: "Video v prehliadači alebo prehrávači videa nezobrazí názov, miniatúru ani pruhy vedľa kamery. Hudba sa zobrazuje ďalej a otvorený prehrávač video stále ovláda.")
        case .de: return NotchPauseStrings(
            pause: "Insel pausieren",
            pauseForHour: "Für 1 Stunde",
            pauseUntilResumed: "Bis ich sie wieder einschalte",
            resume: "Insel fortsetzen",
            hideVideos: "Videos nicht in der geschlossenen Insel zeigen",
            hideVideosHint: "Ein Video im Browser oder Videoplayer zeigt neben der Kamera weder Titel noch Vorschaubild oder Balken. Musik wird weiter angezeigt, und der geöffnete Player steuert das Video weiterhin.")
        case .fr: return NotchPauseStrings(
            pause: "Mettre l’île en pause",
            pauseForHour: "Pendant 1 heure",
            pauseUntilResumed: "Jusqu’à ce que je la réactive",
            resume: "Reprendre l’île",
            hideVideos: "Masquer les vidéos dans l’île fermée",
            hideVideosHint: "Une vidéo dans un navigateur ou un lecteur vidéo n’affiche ni titre, ni miniature, ni barres à côté de la caméra. La musique reste affichée et le lecteur ouvert contrôle toujours la vidéo.")
        case .it: return NotchPauseStrings(
            pause: "Metti in pausa l’isola",
            pauseForHour: "Per 1 ora",
            pauseUntilResumed: "Finché non la riattivo",
            resume: "Riprendi l’isola",
            hideVideos: "Non mostrare i video nell’isola chiusa",
            hideVideosHint: "Un video in un browser o in un lettore video non mostra titolo, miniatura né barre accanto alla fotocamera. La musica continua a comparire e il lettore aperto controlla ancora il video.")
        case .ja: return NotchPauseStrings(
            pause: "アイランドを一時停止",
            pauseForHour: "1時間",
            pauseUntilResumed: "再びオンにするまで",
            resume: "アイランドを再開",
            hideVideos: "閉じたアイランドに動画を表示しない",
            hideVideosHint: "ブラウザや動画プレーヤーで再生中の動画は、カメラの横にタイトル、サムネール、バーを表示しません。音楽は引き続き表示され、開いたプレーヤーから動画を操作できます。")
        case .ko: return NotchPauseStrings(
            pause: "아일랜드 일시 정지",
            pauseForHour: "1시간 동안",
            pauseUntilResumed: "다시 켤 때까지",
            resume: "아일랜드 재개",
            hideVideos: "닫힌 아일랜드에 동영상 표시 안 함",
            hideVideosHint: "브라우저나 동영상 플레이어에서 재생 중인 동영상은 카메라 옆에 제목, 썸네일, 막대를 표시하지 않습니다. 음악은 계속 표시되며, 열린 플레이어에서 동영상을 계속 제어할 수 있습니다.")
        case .uk: return NotchPauseStrings(
            pause: "Призупинити острів",
            pauseForHour: "На 1 годину",
            pauseUntilResumed: "Поки не ввімкну знову",
            resume: "Відновити острів",
            hideVideos: "Не показувати відео в закритому острові",
            hideVideosHint: "Відео в браузері чи відеопрогравачі не показує назву, мініатюру й смужки біля камери. Музика й далі відображається, а відкритий програвач і далі керує відео.")
        case .zhHans: return NotchPauseStrings(
            pause: "暂停灵动岛",
            pauseForHour: "1 小时",
            pauseUntilResumed: "直到我重新开启",
            resume: "恢复灵动岛",
            hideVideos: "不在收起的灵动岛中显示视频",
            hideVideosHint: "在浏览器或视频播放器中播放的视频不会在摄像头旁显示标题、缩略图或音量条。音乐仍会显示，打开的播放器仍可控制视频。")
        case .zhTW: return NotchPauseStrings(
            pause: "暫停動態島",
            pauseForHour: "1 小時",
            pauseUntilResumed: "直到我重新開啟",
            resume: "恢復動態島",
            hideVideos: "不在收合的動態島中顯示影片",
            hideVideosHint: "在瀏覽器或影片播放器中播放的影片不會在相機旁顯示標題、縮圖或音量條。音樂仍會顯示，開啟的播放器仍可控制影片。")
        case .zhHK: return NotchPauseStrings(
            pause: "暫停動態島",
            pauseForHour: "1 小時",
            pauseUntilResumed: "直至我重新開啟",
            resume: "恢復動態島",
            hideVideos: "唔喺收埋嘅動態島顯示影片",
            hideVideosHint: "喺瀏覽器或影片播放器播放嘅影片唔會喺相機旁邊顯示標題、縮圖或音量條。音樂照樣會顯示，打開咗嘅播放器仍然可以控制影片。")
        }
    }
}
