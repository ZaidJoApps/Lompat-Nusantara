extends Node
## All visible text: key -> [English, Indonesian].
const T := {
	"play": ["PLAY", "MAIN"], "worlds": ["WORLDS", "PETA DUNIA"], "settings": ["SETTINGS", "PENGATURAN"], "quit": ["QUIT", "KELUAR"],
	"back": ["BACK", "KEMBALI"], "resume": ["RESUME", "LANJUT"], "restart": ["RESTART LEVEL", "ULANG LEVEL"], "map": ["WORLD MAP", "PETA DUNIA"], "menu": ["MAIN MENU", "MENU UTAMA"],
	"paused": ["PAUSED", "JEDA"], "music": ["Music", "Musik"], "sound": ["Sounds", "Suara"], "language": ["Language", "Bahasa"], "lang_name": ["English", "Indonesia"],
	"kampung": ["Kampung Ceria", "Kampung Ceria"], "pasar": ["Pasar Misterius", "Pasar Misterius"], "hutan": ["Hutan Durian", "Hutan Durian"], "pulau": ["Pulau Legenda", "Pulau Legenda"], "gunung": ["Gunung Membara", "Gunung Membara"],
	"kampung_d": ["Rice fields, palm trees and one very angry chicken. A great place to learn to jump!", "Sawah, pohon kelapa, dan ayam yang sangat galak. Tempat terbaik untuk belajar melompat!"],
	"pasar_d": ["Run over the market roofs. Watch out for cheeky monkeys and rolling durians!", "Lari di atas atap pasar. Awas monyet nakal dan durian yang menggelinding!"],
	"hutan_d": ["Old ruins, bouncy mushrooms, and the Giant Durian who guards the magic gem.", "Reruntuhan kuno, jamur pantul, dan Durian Raksasa penjaga permata ajaib."],
	"pulau_d": ["White beaches, snapping crabs and flying fish. The Giant Coconut Crab guards the sea pearl!", "Pantai putih, kepiting pencapit, dan ikan terbang. Kepiting Kenari Raksasa menjaga mutiara laut!"],
	"gunung_d": ["Lava rivers, falling rocks and fire-spitting lizards. Can you cool down the Lava Giant?", "Sungai lava, batu berjatuhan, dan kadal penyembur api. Bisakah kamu mendinginkan Raksasa Lava?"],
	"free": ["FREE", "GRATIS"], "premium": ["PREMIUM", "PREMIUM"], "soon": ["COMING SOON", "SEGERA HADIR"], "locked_by": ["Finish %s first", "Selesaikan %s dulu"],
	"levels": ["Levels: %d", "Level: %d"], "complete": ["%d%% complete", "Selesai %d%%"], "buy": ["BUY  %s", "BELI  %s"], "bundle": ["ALL WORLDS  %s", "SEMUA DUNIA  %s"], "restore": ["RESTORE PURCHASES", "PULIHKAN PEMBELIAN"],
	"no_shop": ["The shop is not available on this device.", "Toko tidak tersedia di perangkat ini."], "restoring": ["Checking your purchases...", "Memeriksa pembelianmu..."],
	"restore_none": ["No purchases found.", "Tidak ada pembelian."], "restore_ok": ["Your worlds are back!", "Duniamu sudah kembali!"], "restore_fail": ["Google Play did not answer. Try again later.", "Google Play tidak menjawab. Coba lagi nanti."],
	"buy_ok": ["Thank you! World unlocked!", "Terima kasih! Dunia terbuka!"], "buy_pending": ["Payment pending. The world opens when it is done.", "Pembayaran diproses. Dunia terbuka setelah selesai."], "buy_cancel": ["Purchase cancelled.", "Pembelian dibatalkan."], "buy_error": ["The purchase did not work. You were not charged by the game.", "Pembelian gagal. Coba lagi nanti."],
	"win": ["LEVEL COMPLETE!", "LEVEL SELESAI!"], "win_all": ["THE GEM IS SAVED!", "PERMATA SELAMAT!"], "win_hutan": ["The colours of Nusantara are back. Thank you, Bimo!", "Warna Nusantara telah kembali. Terima kasih, Bimo!"], "continue": ["CONTINUE", "LANJUT"],
	"coins": ["Coins", "Koin"], "treasures": ["Treasures", "Harta"], "over": ["GAME OVER", "PERMAINAN SELESAI"], "over_d": ["Don't give up! Your coins are safe.", "Jangan menyerah! Koinmu aman."], "retry": ["TRY AGAIN", "COBA LAGI"],
	"checkpoint": ["Checkpoint!", "Titik aman!"], "extra": ["+1 life!", "+1 nyawa!"], "treasure": ["Treasure!", "Harta karun!"], "sambal": ["Sambal Rush!", "Sambal Kilat!"], "spring": ["Bamboo Jump!", "Lompat Bambu!"], "boing": ["Boing!", "Boing!"], "now": ["JUMP ON HIM!", "LOMPATI DIA!"], "boss_durian": ["GIANT DURIAN", "DURIAN RAKSASA"], "boss_crab": ["GIANT COCONUT CRAB", "KEPITING KENARI RAKSASA"], "boss_giant": ["LAVA GIANT", "RAKSASA LAVA"],
	"win_pulau": ["The Coconut Crab lets the sea shine again. Well done, Bimo!", "Kepiting Kenari membuat laut bersinar lagi. Hebat, Bimo!"], "win_gunung": ["The Lava Giant has cooled down. The mountain is calm!", "Raksasa Lava sudah dingin. Gunung kembali tenang!"],
	"tester": ["TEST VERSION: open for testing only, nothing was paid.", "VERSI UJI: terbuka hanya untuk uji coba, tanpa pembayaran."],
	"s_move": ["Move with the arrow keys. Press SPACE to jump. Hold it to jump higher!", "Gerak dengan tombol panah. Tekan SPASI untuk lompat. Tahan agar lebih tinggi!"], "s_move_t": ["Hold the arrows to move. Tap JUMP. Hold it to jump higher!", "Tahan panah untuk bergerak. Tekan LOMPAT. Tahan agar lebih tinggi!"],
	"s_enemy": ["Angry chicken! Jump on its head.", "Ayam galak! Lompat ke atas kepalanya."], "s_spring": ["The bamboo spring lets you jump very high for a while. Look up!", "Pegas bambu membuatmu melompat tinggi sebentar. Lihat ke atas!"],
	"s_angklung": ["Play the angklung with E! Music wakes sleeping platforms and stuns enemies.", "Mainkan angklung dengan E! Musik membangunkan papan tidur dan membuat musuh pusing."], "s_angklung_t": ["Tap the angklung! Music wakes sleeping platforms and stuns enemies.", "Tekan angklung! Musik membangunkan papan tidur dan membuat musuh pusing."],
	"s_sambal": ["Sambal makes you run super fast!", "Sambal membuatmu lari super cepat!"], "s_boss": ["When the Giant Durian is dizzy, jump on his head!", "Saat Durian Raksasa pusing, lompat ke kepalanya!"], "s_mushroom": ["Bouncy mushrooms! Jump on.", "Jamur pantul! Lompat ke atasnya."],
	"shop": ["SHOP", "TOKO"], "next": ["NEXT LEVEL", "LEVEL BERIKUTNYA"], "wear": ["WEAR", "PAKAI"], "wearing": ["WEARING", "DIPAKAI"], "shop_d": ["New clothes for Bimo! Coins from the levels are enough.", "Baju baru untuk Bimo! Cukup pakai koin dari level."], "need": ["%d more coins", "Kurang %d koin"],
	"merah": ["Bimo Red", "Merah Bimo"], "laut": ["Sea Blue", "Biru Laut"], "padi": ["Rice Green", "Hijau Padi"], "kunyit": ["Turmeric", "Kunyit"], "manggis": ["Mangosteen", "Manggis"], "malam": ["Night Runner", "Pelari Malam"], "kelapa": ["Coconut White", "Putih Kelapa"], "emas": ["Champion Gold", "Emas Juara"],
	"s_crumb": ["These boards shake and fall! Keep running.", "Papan ini goyah dan jatuh! Terus berlari."], "s_drop": ["Durians fall from the trees! Watch for the shadow.", "Durian jatuh dari pohon! Perhatikan bayangannya."],
	"s_goose": ["A goose! When it honks, get ready to jump over it.", "Angsa! Saat ia berteriak, bersiaplah melompatinya."], "s_crab": ["Claws up? Then don't jump on the crab. Wait until they are down!", "Capitnya terangkat? Jangan lompati kepitingnya. Tunggu sampai turun!"],
	"s_fish": ["Flying fish jump out of the water. Wait, then go!", "Ikan terbang melompat dari air. Tunggu, lalu jalan!"], "s_clam": ["A springy clam! Jump on.", "Kerang pantul! Lompat ke atasnya."],
	"s_lava": ["Lava! Don't fall in.", "Lava! Jangan sampai jatuh."], "s_lizard": ["This lizard spits fire. Jump over the fireball!", "Kadal ini menyemburkan api. Lompati bola apinya!"],
	"s_bosscrab": ["When a coconut falls on the crab's head, jump on it!", "Saat kelapa jatuh di kepala kepiting, lompati dia!"], "s_bossgiant": ["When the lava turns grey, jump on the giant's head!", "Saat lavanya menjadi abu-abu, lompat ke kepala raksasa!"],
	"clothes": ["CLOTHES", "BAJU"], "hats": ["HATS", "TOPI"], "take_off": ["TAKE OFF", "LEPAS"], "caping": ["Farmer's Hat", "Caping"], "blangkon": ["Blangkon", "Blangkon"], "peci": ["Peci", "Peci"], "pancing": ["Fishing Hat", "Topi Pancing"], "koki": ["Chef's Hat", "Topi Koki"], "helm": ["Durian Helmet", "Helm Durian"], "pantai": ["Sun Hat", "Topi Pantai"], "mahkota": ["Golden Crown", "Mahkota Emas"],
	"jump_b": ["JUMP", "LOMPAT"],
}
func t(key: String) -> String:
	if not T.has(key): push_error("no text for " + key); return key
	return T[key][1 if Save.data.settings.lang == "id" else 0]
func touch() -> bool: return DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args()
