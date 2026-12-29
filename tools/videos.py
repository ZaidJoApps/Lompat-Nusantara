"""What is in the advertising videos (tools/make_video.py). at = second in the film; beats = length; z = how close; lead = look ahead; look = stay at this place of the film; top = first line shown; words: from beat, to beat, [English, Indonesian].
Kept secret on purpose: the volcano, the crab, the lava giant, the lost temple."""
ALL=[("chicken",4,2),("monkey",4,2),("goose",4,3),("durian",4,1)]
SOON=["Coming soon\non Google Play","Segera hadir\ndi Google Play"]
def c(film,at,beats,**k): return dict(film=film,at=at,beats=beats,**k)
VIDEOS={
"google_play":{"size":(1920,1080),"music":"kampung","chase":ALL,"end":["Are you coming?","Kamu ikut?"],"end_beats":9,
 "cuts":[c("kampung1",6.2,6),c("kampung3",11.4,4),c("pasar2",9.9,5),c("ride_teh_1",24.3,6,z=1.31,lead=90),c("ride_teh_1",29.4,5,z=1.31,lead=90),c("maze_malam_1",26.0,5),c("maze_malam_1",40.0,5),c("hutan2",14.6,5,top=95),c("duel_durian",1.65,3,look=1200),c("duel_durian",22.3,5,look=700)],
 "words":[(0,6,["One small boy...","Satu anak kecil..."],0),(6.3,10,["...one very angry goose","...satu angsa galak"],0),(15.3,21,["No brakes!","Tanpa rem!"],0),(26.3,31,["Don't get caught","Jangan ketahuan"],0),(31.3,36,["Shhh...","Sssst..."],0),(41.2,44,["Uh-oh.","Waduh."],0)]},
"tiktok_1_slide":{"size":(1080,1920),"music":"seluncur","chase":ALL,"end":SOON,"end_beats":8,
 "cuts":[c("ride_teh_1",24.25,5,z=1.31,lead=90),c("ride_teh_1",10.1,4,z=1.31,lead=90),c("ride_teh_1",29.4,6,z=1.31,lead=90),c("ride_teh_1",37.9,4,z=1.31,lead=90),c("ride_teh_1",44.4,4,z=1.31,lead=90),c("ride_teh_1",47.9,5,z=1.31,lead=90),c("ride_teh_4",9.3,5,z=1.31,lead=60)],
 "words":[(0,9,["One leaf. One hill.\nNo brakes.","Satu pelepah. Satu bukit.\nTanpa rem."],0),(9.3,15,["Sambal power!","Kekuatan sambal!"],0),(15.3,23,["Duck! Jump! Duck!","Nunduk! Lompat! Nunduk!"],0),(23.3,28,["Don't look down...","Jangan lihat ke bawah..."],0),(30.8,33,["Oops!","Waduh!"],0)]},
"tiktok_2_night":{"size":(1080,1920),"music":"malam","chase":ALL,"end":SOON,"end_beats":6,
 "cuts":[c("maze_malam_1",38.6,4),c("maze_malam_1",26.0,4,z=1.1,look=600,top=95),c("maze_malam_1",40.3,5),c("maze_malam_1",20.1,3),c("maze_malam_1",58.4,3),c("maze_malam_2",3.9,5)],
 "words":[(0,4,["Rule number 1:\nstay out of the light","Aturan nomor 1:\njauhi cahaya"],0),(4.2,8,["RUN!","LARI!"],0),(8.2,13,["Shhh... I'm a pot.","Sssst... aku guci."],0),(13.2,19,["Almost there...","Sedikit lagi..."],0),(22.4,24,["Busted!","Ketahuan!"],0)]},
"tiktok_3_chased":{"size":(1080,1920),"music":"boss","chase":ALL,"end":SOON,"end_beats":8,
 "cuts":[c("kampung3",29.6,6,lead=0),c("kampung1",6.4,5),c("hutan2",14.6,5,top=95),c("hutan2",2.7,5),c("duel_durian",1.65,4,look=1560),c("duel_durian",13.6,4,look=960),c("duel_durian",19.9,3,look=540),c("duel_durian",22.4,4,look=600)],
 "words":[(0,6,["Why is everything\nchasing me?!","Kenapa semua\nmengejarku?!"],0),(6.2,11,["Angry chicken","Ayam galak"],0),(11.2,16,["Cheeky monkey","Monyet usil"],0),(16.2,21,["Falling DURIAN?!","DURIAN jatuh?!"],0),(21.2,25,["Oh no.","Gawat."],0),(25.2,36,["Who invited HIM?!","Siapa yang undang DIA?!"],0)]},
}
