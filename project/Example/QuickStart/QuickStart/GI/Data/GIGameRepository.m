//
//  GIGameRepository.m
//  QuickStart
//

#import "GIGameRepository.h"

@implementation GIGameRepository

+ (NSArray<GIGameModel *> *)gameList {
    return @[
        [GIGameModel modelWithGameId:1461227817776713818LL gameName:@"碰碰我最强" homeGamePic:@"gi_home_ppwzq" gamePic:@"gi_icon_ppwzq"],
        [GIGameModel modelWithGameId:1461228379255603251LL gameName:@"飞镖达人" homeGamePic:@"gi_home_fbdr" gamePic:@"gi_icon_fbdr"],
        [GIGameModel modelWithGameId:1461228410184400899LL gameName:@"你画我猜" homeGamePic:@"gi_home_nhwc" gamePic:@"gi_icon_nhwc"],
        [GIGameModel modelWithGameId:1461297734886621238LL gameName:@"五子棋" homeGamePic:@"gi_home_wzq" gamePic:@"gi_icon_wzq"],
        [GIGameModel modelWithGameId:1461297789198663710LL gameName:@"黑白棋" homeGamePic:@"gi_home_hbq" gamePic:@"gi_icon_hbq"],
        [GIGameModel modelWithGameId:1468090257126719572LL gameName:@"短道速滑" homeGamePic:@"gi_home_ddsh" gamePic:@"gi_icon_ddsh"],
        [GIGameModel modelWithGameId:1468091457989509190LL gameName:@"数字炸弹" homeGamePic:@"gi_home_szzd" gamePic:@"gi_icon_szzd"],
        [GIGameModel modelWithGameId:1468180338417074177LL gameName:@"飞行棋" homeGamePic:@"gi_home_fxq" gamePic:@"gi_icon_fxq"],
        [GIGameModel modelWithGameId:1468434401847222273LL gameName:@"扫雷" homeGamePic:@"gi_home_sl" gamePic:@"gi_icon_sl"],
        [GIGameModel modelWithGameId:1468434504892882946LL gameName:@"你说我猜" homeGamePic:@"gi_home_nswc" gamePic:@"gi_icon_nswc"],
        [GIGameModel modelWithGameId:1468434637562912769LL gameName:@"数字转轮" homeGamePic:@"gi_home_szzl" gamePic:@"gi_icon_szzl"],
        [GIGameModel modelWithGameId:1468434723902660610LL gameName:@"石头剪刀布" homeGamePic:@"gi_home_stjdb" gamePic:@"gi_icon_stjdb"],
        [GIGameModel modelWithGameId:1557194487352053761LL gameName:@"TeenPatti" homeGamePic:@"gi_home_teen_patti" gamePic:@"gi_icon_teen_patti"],
        [GIGameModel modelWithGameId:1472142559912517633LL gameName:@"UMO" homeGamePic:@"gi_home_umo" gamePic:@"gi_icon_umo"],
        [GIGameModel modelWithGameId:1472142640866779138LL gameName:@"排雷兵" homeGamePic:@"gi_home_plb" gamePic:@"gi_icon_plb"],
        [GIGameModel modelWithGameId:1472142695162044417LL gameName:@"台湾麻将" homeGamePic:@"gi_home_twmj" gamePic:@"gi_icon_twmj"],
        [GIGameModel modelWithGameId:1472142747708284929LL gameName:@"狼人杀" homeGamePic:@"gi_home_lrs" gamePic:@"gi_icon_lrs"],
        [GIGameModel modelWithGameId:1490944230389182466LL gameName:@"友尽闯关" homeGamePic:@"gi_home_picopark" gamePic:@"gi_icon_picopark"],
        [GIGameModel modelWithGameId:1490944604005199873LL gameName:@"大话骰" homeGamePic:@"gi_home_dice" gamePic:@"gi_icon_dice"],
        [GIGameModel modelWithGameId:1557194155570024449LL gameName:@"德州扑克" homeGamePic:@"gi_home_dz" gamePic:@"gi_icon_dz"],
        [GIGameModel modelWithGameId:1582551621189419010LL gameName:@"桌球" homeGamePic:@"gi_home_zq" gamePic:@"gi_icon_zq"],
        [GIGameModel modelWithGameId:1572529757165293569LL gameName:@"连线激斗" homeGamePic:@"gi_home_lxjd" gamePic:@"gi_icon_lxjd"],
        [GIGameModel modelWithGameId:1559030313895714818LL gameName:@"麻将对对碰" homeGamePic:@"gi_home_mjddp" gamePic:@"gi_icon_mjddp"],
        [GIGameModel modelWithGameId:1564814666005299201LL gameName:@"科学计算器" homeGamePic:@"gi_home_kxjsq" gamePic:@"gi_icon_kxjsq"],
        [GIGameModel modelWithGameId:1564814818015264770LL gameName:@"疯狂购物" homeGamePic:@"gi_home_fkgw" gamePic:@"gi_icon_fkgw"],
        [GIGameModel modelWithGameId:1585556944972623874LL gameName:@"魔法大乐斗" homeGamePic:@"gi_home_mfdld" gamePic:@"gi_icon_mfdld"],
    ];
}

@end
