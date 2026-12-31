--[[ DalaTrees33 (Studio, Edit; 1 Jan 2027). Better trees for DalaTown33. Within 300 studs of the roads, crossing, toll and bridge leg a player can drive,
	trees are client kit trees (ReplicatedStorage.YgnKit.Data_DalaTrees, LOAD 300 like Data_Dala): the city's own street trees and palms (ot1, op1, op2) beside
	the road, light ones of the same leaf pictures (new templates OKA_dl1, dl2, dl3) behind. Each has a far look in Yangon1to1.Green.Far that the kit stream
	hides while the near one is built. 300 to 640 studs out: the far look alone. The old lumps there go; the cheap trees further out stay, thinner. Made by tools/yangon/city/dala_trees33.py (never edit by hand).
	T = loadstring(this text)()     DalaTown33 must be in
	T.check()    reads only          T.count()    numbers
	T.go(id)     id = model id of build/swarm31/dalatown/out/dala_trees33.glb. Works by itself: read T.say() until it says DONE
	T.undo()     new trees out, old ones back (needs ServerStorage.DalaTreesOld33)
	T.clean()    after your yes: throws the stored old trees away (then undo = T.undo(), DalaTown33 T.undo() and T.go(its id)) ]]
local T = { st = "not started" }
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V = Vector3.new
local STORE, DATA, FAR = "DalaTreesOld33", "Data_DalaTrees", "DalaTrees33"
local X0, Z0, GY, SAFE = 29000, 47700, 14.2, 48960
-- name, triangles, middle, size (studs, foot of the trunk at 0)
local PIECES = [[
dl_rain 120 -0.876 17.219 0.199 35.078 35.376 34.881
dl_broad 118 -0.436 15.022 -0.364 26.595 31.000 27.565
dl_palm 144 5.557 20.653 1.189 23.196 42.174 24.638
df_rain 16 0.420 15.512 0.124 30.293 31.866 29.999
df_broad 16 0.000 14.805 0.000 25.330 30.454 25.447
df_palm 34 5.390 19.704 0.478 24.251 40.299 22.753
]]
local TREES = [[
MS0IyjXIQ01CHiY0Qg0RHicESD0PsRW8Rf0aida2SR0ciTUASa0KnQRyMo2yzzXUJ63LSkWQPs2qiWWEPp1_MXSWPw2FicXMPC2tiaWQPA3FHibEQC1cCVWIPX1QiaYcPL2bHecUNy23yaYqP91nzdTQOf2lTdVINW3IyWY8OD33yVVg
P32CybVQXr1fiVT8XL1cnUUwXW1qsVOOYQ1rHfZGZY2PsUQmZg26iUT6a52KybXCcW35ydZSd62rSdWYe12mzzUqL04LzzX0Qa55iWVqPz5JiQS-On4WiZYoO34YsVYkQI3eiSTKOQ4qCWW-OV3iHcYEPI4zCcXSOW3MsSTCOi4AneYA
O03nyUWgNK56ScUyNr4FScTGNo4pTpXSUP5IcUUeUa56MSXgU-51nQQWVk5LHQOeY44nsWQwXJ5FMXS-XX3_iYTCYU3uiUVwXz3rsVXQYk4IiQPAXd4iHZZ6Xt53CTRQWH5CCTQQY15IMXVeY_3UMUPAZw4USXY8c040TzTebT5ISiUs
dw3USpZsdC3uzzZ4IW6KTtaUM16NSXW8Mo5tSaZiMG77zgW4JS5fzwZiKD5uSnSGJk6rykTwLM5qylZIQo5YsSW8Qj6JnQRIQS69iPRYPg6Jnfa-Q56xCRQIO470neYCPj62sUOUOX6CiTSIOU6ciVS0Q26gCRQWPK73HZW8QI5UMTQi
Q960sWXkPA6ZibYkNd5cCbVOPa6oHYW4Or5-HXVYPO5tHZWIOV5hsXW8PH67sSRiN-5rCXS2O96PHcYmNq66nca2Q56TMUT-OA5VsRUeOn6_sUQ2NW6mnZWQNE70ySVSTv72gSSmRn6E1OO8R25PXRReUo74CNO2RO6GCNPcRH5aiNOS
U65SCVSaUL70MSWqV75QCNR6XT6uiUWeVs5ZHiYWVE70iNQeWg64HXToWK5uCTQAXo64CaXeXU6UidcgXh7KsRQCXB5zMUTQXb5TCXToWA6ZMWQuVi6wnWW2Xp5lsUUMWp6XMTPgX96FiURyZ36lSVV8c15pShYubO6sypTacq6oysSa
d95iSqRIIM92yjVKMX8gyVVaLc96ydSmKU7vysZmQj7tiPRCQZ99CNPOQL8PHbVwQM80nXXANS7ssTUUPp8PCTQUNo8siUVqOm8jncZcNh7dMTOkPq98iUTOPM7nsTToOg9GMUQoOX8LiYXCPk8gsSSsPE99CfcGNy7zCTUmNu8LCaVY
OC8hsVNEOM8_ieYIP88MiaVwPr7qsSU6N88czscuRo9G0QQCRh8KXPPsTs92WRROTm7u1MMwQu7Z0RRSQy8SHQSaTw8THQT8Tp7hCUUuUH8KiQQSU67oCNQ2Qy8iiPS2Ro8UiNRKRJ93CWVEVu7PHfWOVW7vnbZwX98MiWXSYa9EziVk
Y68dycZeYy85zjckZl8TydXQIlB7SjYaMhAMybWOLhAXSfXcMbB9ybWEL9B8zza8JdB8TzVaOfAinbaQNxAfHicoOsAysTUSQ5AhCXSyPwARngYINpA-iYWUP99bCbYqNhA4MRXUQ1AwMVXyPjBHHXVYPaAoCUTuOtAGCbXoQ3B8CNNS
OuBEnfcwNDAyzlVyN89vSXVcNDBHydXMTyA1AVVGR-Aa1PPsUEAqXNNoQvAYnTVIUfA0iORaURAdnQQMQuA1HQSYR9AyCURGRJAdHZVaTv9PiTR-UnA_iTR0UdBDnVXURNB9iNS0V3AsHTRaV0BBHWSWUyALCPQSVaB6HbZ8W-9vHiZM
VdARiNRGVaAvMTXMVMA5iNS0VoAgCWXkVEAWiNSqY4A4STUKY29UybXwdGAHSpYAd09YSmZeIiDJTzUCJpCWyfZ0KSBcSdWaLqD0yjSMMZCAzsceQsCbHRQyQbBtCPSKODCHHicuOXCeCZXKOPBaCaZsP3BaHhc4NyD6iZVcQCBynVSQ
PqCjCTVwP9CisWTWNtBSMXWUN-CjCUVIPlBXiYUwQSCgCXWKQWCtiOOsPsCAnfaQPpD6CdZYOuBsiVVWQWD6HXUQPmBpiWWWOwD5CYYGQPCBCUTWNXC3SST-NJCdyUQIN7BczqZAU1CxAUUKUeB_cTTWS0BlWRRMR_CYWOOURjB_HWUY
UoCziQQaUmCDnbZgT_BxncWwU1DBCWTmUXCjnSRYULCAnYV6UJDLnQPYUiBZCNP4S0DLCRQGQvCCCXXiRYDBCSRYRNCwnTWcRZBpHbUMUYD9sRTcTyBfnUW6QwCtiTSAVODFsVPaVOChHZUYVFCwnYVYV8BrCNNIV1D8iXXGVnCmCPSu
ViBRHQRgWBCmMWXWXNCfsTPmVNCHCNROVcBviPOuXiCMnWXgY1CqHdVSWCB_ncZAW3DGCYW4XDDHCVVoWZD3HcWEVlBisTTYW0CIsUPgX8CMnaVuWbCMCSVsWhDLMSRYWkClHYToXnD6HfXkYdClyaUwZSClySTMa_B-TvVmZGCOycS2
ZID3yZVGafDCTzZEcrC6TzcSdACnytZUIjEISrVyMeDyyYUoJVEPTzYEQXDWiUTKP6E5icZWOvDOHeaMN-E5Hib0QIDknZVMOcEkicViOiEOMWVOPCEVHgYIPxDyiWTmO8EWMTOaPrDbHcXEQXEGCfdcP2DhHiesP1EznUTONyDPsWOy
QNDzCPPgO3EviYW0NSEHzpYONQDbTgYEN8EkznWmS5FE6SS0RkDUcSSERPE56TTeU3EE0LLcUfDWWQQ8QvF7ndZiR_EsHSTiS7DpCNSeRSDnCNQkRIFEiUUeRUEHngdqRSEXHRRaUIFHCQQ-UZDqCTTSUsE7HicAUtFLsSRUUqF9CNR8
U6F4MSQoV0EvWVVyUvEQCUW6VZEsCNRSXPEVsROyVtDhiOR4VjEQCSVIX9F3HfbSX4E8HgZwVvFJCNQaYCEusSR6XcFBHWVsXiEyMRWsY2DlniZ2Y7F7sTV0VZEAsSPUWkDoCYZ-WGECHidcXBEoMTT2XdDTniYAYAEWngZYWtEQHaVg
YqEhSbTQYWEFScXycaDVzqZgZUDNyUQgbZERztYKYzFJSYVSZhE2TdWeaRETTsccZnF2ztaALSFTydZOKCG8yfY0LTGGTqY0L7FuSdYsLhGhSpZwOWFfCRTUQrHAnSRmQSHLCYZUPXGYHiZSQUGaMURQPGGribXQOrHCniZ6PgFvHiZi
QWFXnQQEQaFmnRPwNgFfyXZWMwHGyUQmNZGnTncINZG6TjWqT_FRAWWIU7GXgWWoSFGV1QQARcFycTTGR3GiiNOeRpGSHRQ8RZFXMTPwUMHIiNQMS2GxHRQkRxH8HWTeUOGKiNOEU4G4nQP6ULFXiQSIQ_FpHXXoRiGAHZWYUnGfCNOW
RMH9nYX4RCGviNRcULFnCNQ8UvF_gWW8VBG9iNQMV1FpnUUsXKHBMVVmYGGKiUTyVvGjiNRoWVGeHZY6XPFfMRUCYDFhMTQaVtFmsSW8XeFuiZV-XQGrCaYyVsGKnUVwXMGSMWNWWzGGiVTUWpHECWTkYDFOCUToWQFZMSOeZfGSyUWM
bbGKSkVyY_FfSbTIZMG_SaYwY-GeScSIagGYTzWachGaTzWCdiGZynYSIGIwzsWYMmHaSbU2KeHzztZmMoJCzqU8MbHxzgV8JNJAzzVMJsHcylZCNXJEsVXoNPIwnbV-OeIkMUTgP9HnMSUyOYHjiUTuNoIDiST6OWIGnfZKQ1JAiXTA
NzIinieAO8HyifaIOXI-MXUqO5JCCaZeT_HmcUUqRsIa6UUMRhJCcUUAU1IsWMMmUlHjnQRWU6I9iUUoULJ2nUUCRUIVHUTQQ_IRCNQ2UiIFCQRyVEHbMRUqVJHMnZU0VSI1iSVEWFHfCSU-W-ICCdWIVnHnMVVSXtI7CRUkVtHSnYXc
WTI2MRQ2XHHeiZVeWDINnaWEXKISncXcXYJ1neZCVVIHMVTiYZIdyVTCZVILTiasYzIIyUTuaYIEyiWcaDJ7TzUibmI2SkV8FvKaTsWsGNL1TjaeILKByaWAFsLAzXSmIBJeScToImKdSdZ6HYLDzfUWGxKbyXSeHQJSyaXoHcKjydY4
LLLCHbaMMLLIidZSLfL0MTYkJbKoydWiJ0LGyZYeJ5JizjZuL-KUSXYOKcJszqcwLKKUSfV-KgKRScW-LjJmSoWcQcKsiOSWQfL3HRU8Q9LAHba0PxKniVXKPdKYHXWGPOLEnQTiP-KPHQSQNvK9CVT2NwL5CVU8OBKhMWNsOeKGicWq
N6KpifYyNWKaMTY4OJJ-MUWIOKJXCTQSOyL8HYWWN6JrCfb0OfKrCUVaORL7MVUgPNL1HZUqPQKJHiesOtJynidGMwKTCZX-NJKIMRYkNKL5MXUoTrKr6XXcTpK10LLsQwKfWQQmRAJTsVXIT-KNiONQUqKaiRR2U8KAnRQ4Q_JiiPRA
UlJ-iPQAUHJaMTSEUuKMnXSyV2JcCNRMWYK9MXT0VWJnMVY8XcJYnbaEWqJQCfcEWeKlMTWeW_KIiWX2YpKETfZWY8JQSTUIYrKezqaQYEJlzjU0YiJPSWWwYOKwznZSZwK1ygWUZVJSSiZkauJUyrZyaXL5TzcAZjKpyrZ4bxKVTzcC
EhLkzWMUIQMAyPLqHmLmTaTuFONDyUVUK_LnCPPgM7LdsWOsLkLNiWW8KoMUnURcKnM4CRRIKOMAHSQeKoLZMVV4KZLoHSR8K3M4TZQsJaLbySR0JrMGySOqI-MSTdSWQQLW6UUMOMMIAWWyO1N6WQQ6ObMgiNRMP4MNHRUMPcM0HTQu
PQMDiOOWNyMKCNSeOZLssXWMP0LvnQTUNWMKCSR0N_M3CaUcPiMPCPRkPWLXiNPkMvMeHSSePqMBHWUCNbLsMXU0OKLbniduNmLMMUUsMvLNMUOQOwLeiZZeMvLkCZWESzMCWQQ8ThM5HQRKUKLPHWXYWbLjngbuXwMqniakX2MXiUS4
WxLSCaVYWeM3nicyX0N9iPOGXWL-iVUkWVMOsUOAYrNGiPSyXQNECPQKXfMFCVXyYZMrCXYmWcMsCVR6VZLWCcawXzMViYU-XBLhMRSYYMLxCWXmXJMnngZWYwN2sVR0ZMN9sTT0Z-MiSUWoZzMzyYWWbyMNTnc0bIMoTpYEZxLlScWy
cIMwTlYybTLYycS6ZoMHycZgc6LeTqaGd8M3TjXAecMfTlYIdiMWTmcidFMuTncueLNLSXVGeUN1TqaydoM8SaZ4d2LczzXeEFOezcPaGyOKzlayHROuSbTEGnPKSVXWFENRTcS4FdOCTmVaFIOZSXTgILOgTpaoMeN-nQUkMgOCHWXo
KbOSHUTqMTOrnSQcLwOUnQQiL0ONHTTSKFOyCUVwLNNtiNRUKOPDsXOWLZNfMVT0LyNoCWVaLXO4CNPAM8P8sTTYKMO1nVXMMTOaHWVAKHOeMSP6LwOriRTgJhOLMVSYKfNinYXqKqOeMWYsL6OqnbX0LBOBsWT8LLOeiNOsJXNqHWSi
LxO7iPSMKdOFCNNSLcP5ndbWKFNcHVR8JcOzztXCOlOz6XXaNMOHWUUqOzPAHXVoO5PBCRR4PdOuCNO0N1OyniakUZPFcUU-RSPIWRRKSGPKHWWES8OrCOSqSKORsRWGV1Np6XXCWmNt1PPUV_NUHXYyWwNWnYYSXBNiiPQSVsNgHQTi
VaNZCXUsYpNXiNPMYWNxnYXSYgNjiNScYKNZiQRMXyNniOOWZHNfnQPSZKNTCQRkZAOAMXTeaxO0zfceeWNlzdTGeAOYzZUef8NlzcWcezOVzdVAEjPRyZTEHFPnSXUQI0Q9SWU4ICPRSYVuILPxSUUoHaPMTlWMHEQlydTMH9QGTzcA
GgPmzjVaGgRBSdTSG6QqScUqFfQ8zvWQLgPysWOILwQdnicMLLPjHiYcMGPSidZiLbPSMSScMTR4CTSKM0PjiSRIKtPOCfXuMbQNsROeLjQKnZWCMkPdCWWeMPP_CYTAMVQmnbWKJqPdzfS6L1P_zfTUK9RGSZZQJWR6TdYwJkQ7TdUe
LmR0TpZEK3QUzsaSL1R5SfTsP6Pn0QQWOYPliNO6PNPWnQRmOrPNCNOQOuQECPTuO4PmCNPgOQPyHXUwNWQ5nQQsOnQaiNNwMwQACVW4OoRFHQScNbQfsUYcNJPjHZUwOrR2nXSaNTPunQTcN1QYiRRKOSQACSVyNLR3iNNGQlQ-iRTc
NnQRnRSQNDRJMWPiOHQVsWTgPBQXMURCNOQTsUWkTGPMcXX2SsPvCNPMTuPMnST0TYPWHYW0UJPPiNPqSxPWMSPSSAPqnWVQULPtHieKTHPqncWUUePdHSV4SpRDniakTmQqHiZaRFQ-nWSsUgQQnYXYTpQ6CbYATvRAHidWTCQzCYVk
UeQqMRPkT9QAsUWOU7QWCXVMSzQOsSWMSERKnVUQUaR9nYWUSLQ3iNOiWAPfWRRiVWPgiRSkV6PaCNPiVoPrsWPMV2Q7iaZuX9PUsUSwYkPbMXQIWtQgndbqXJQWncWqVpQ-CcZ-WqQCCUWgYIQtiYW6VCQuHWSoXVQ9CSSKWBQ3CUSA
YpP-HZY6YBQWsWVqXIPuMSUeWtR3HbX2YHPynQQqYhQiMWYoWDQXHfckVBQbHiXeX_PiCRPgX0PhiRTwWIRGCUSKZLQ2CNNaZgPqsWV8ZiPcCNSSYuQHniYsbaQWzlXganQAzcXSZiQ2zaTebmQDzZQsalPxSQRSZbQuyVXmbKQrzgWA
cSPmTfYqZ1RGTjYkcGQgSdY6a6QDzgUidsQSSLKudmQDTXa4d5QnSVRacvPvSTU-dHQNTfT8e5R2SaTgdBR5znZ4LZTBSVU4MASGTjZ2MNRMzmV4JBSWSTT-LVSJyTTKMsRizaP4LERQziWYJ3SoTna0LUS3SVXOKzTHTtZWMiTESTUu
JHSEyTRMLqRRyVUAMBSjTsZyJWRtTmWqOgRhiNOKO-RSiNPwNkRlTZSqRsRPiNPiSCRXHQRyRNRMCNPKRVRYnQTQSiRbiVRYS5TAzdVwUbS-yVS-RxSGyPXAUYS0TnWaUrTGyTWcSXSQycSUScS3zmacTQT7TsY8S9SmTjTeSdS-ziZi
ThSgTpXQWVRryhZcWmSdzzU8VkRlycW6VaSESaX-XUSJTzcQcDRoycZEZ7RbSWTmZqT9zycicoRxTjT6b6SFyqZ6ZNSZTzVCdhRiTiXSd8RSzdQWMRU8SRQKMaTgyRS6NsUGSNLQREUKSTP8ThUCSXV8TuTwScT0S_TyTqUoUtTezpaS
]]
-- the middles of the old trees that go
local GONE = [[
IK6AcPD0jsdhK8mY7YGMNIr4SRBOmSMndD0b0Y_QJdcFIbOnjQL1Nu69hb8Kb_nSuJNNZUIVs-4GzM5ETusLaJUpc0E7sLsGKs2iG5MSAM67uEJ5c72HDOMAY_qWglHsbEO7qU-ufcViCbuBaYzK9wGg8M2Ftr92POrZKfis-Q
V0JI0aXaZqnWMesPgna-FsbIeMdIj2VBcfCcoXiUZTpLsWBJC4Z6dQCLaNTOIAL8oZzrhCGyrIiNs13sLq3G0thtCyGI8s8I06Y6Jot30d9nQmmNcuOJN87-4GqwWRiZUGCi6JUq_bvAJvM7eOqHVURSKCeYGZ5aGMLG4IBes6
UPZEKF37lQdFYa6N26egN73heOL2Fm9yL3Ensbw0KGbUmbZq5ALM5JAKvd2-KmLXAEU56GLLsRSLN7PgLNLzmR4tQgAzb180UaswGFM7yRPtPkYEKy2RhaFqZ44_uPi5LKbLbdcKH62s8lb6aUW52mOA1cI1c4w6U_ooiM7sIA
6xLuoM0HbmSDG6QcZ3NsXoJHQZaLVo7va_UYUcSsPcb8SuFdK2UNK54dBGz-IVdTWNW594Of54IY629kYxpqqPAnewFeMY0MCdBIJwLJuJrra0TFcL-G5cjAKV6REGmMA6cA4bOHQqt0Ik3aKoZLvAXwI3EOJMycNJNG0ZN4Fu
qAMBcXV1dcHB6a0OfWhop0M8eQXJDyZfK74Lmc9mJjcXcgbM-OGsLM8KGMA2HRcDsPQr4eLhqxocia96uQMzCcH2akI67skOd3hgLf5G2mYbyCI_bKIQ1nggJZbHEt9N0MjNseiFdM2yDFrkedCcnSXK5iQaBqnqJXMziOx3HO
Fu6ByQmOJWFR5IgO30twNur2S9XLG6OeYg-KP70IQZdOsbMZG2T_55q9653-Y32NkZSqK2r2tEULNNZksWMzq164wwLZtIqMvdFCWZZGuJWsnYKZ5SMMNsrmLJb7cOPovCMFMN8NW1h-JGNUylRsymOgMwuZyblYUe7UcImb9e
3Rb46QF5EiVEZEaUlYxeirMj4Kl5HIa66ZUHaM5M57Kz4K1sUWc6rueLjMb4blKWiN_1TE29qwSd4q3QZjrMAJ_6LqI6Xv2OYs-ic_5I4YiqsEuiMT4N_0yUIl8piWgnX0Gu8dMGW4tkHcrBaQDeDMWvbuCIHakYQvpE0H6uZg
YHcjyUKnlwuj5tUOV1QsXNJAMlysmAUJ2XUO4qpA1Yb0MKpLdgGKbU6XfbZkKFMYWN96hCIIbK6OVnZ4ufN8-UtZCGdlrn6J54x2eYM8SNO6dOJyrQ6NxraysI6qmMT6DWMJbKiL2MW0uMMTggat2GSQm9kIlbZ-d3bPWiktY-
LiIeQYp6VQCAOsaXc1NEcSMRyIKcUwQSXYIKFs5wEjsMoMyJHOFNrpC8gabsrAtAgMf3V2fGtZGJ0bWMqDMFKe6smWO-6IYadZIuJXLXWIhM5OK3cdSUspXguXMJ6P8WpmWnN9snDsi2MDtSaMx6YWUvaMgLAs2uNp1CiJ_ucS
MbcbwVR2qi4hazAWW85o684cIdO5xianMREXFeYSYMMQEIm2noYprAAKg5xIPptoiNnc-iPjHWcJNcsQNKnHcQh4CiJpqyuZoraGJi1jSAps0sP38mEMU7t8H4uHgI9qw6KKLDSXr0QWYR0TCJrKPmMKMzQc4Mc4oZ68SUJMMM
R7ZAmlsMv-FYMPWc032cOfrDOKssMCK2bWwZM78-JLKoqbZceKVZ3YgULZuYM1XgAHDshmcG6gePhudmTr2GkWGJYqa870OJjpWWZhMWmiLsgCQCI_AOD0n2ORLHkekcSIQ8bIUOUt3-bRnKWOuuamNyX_K9Ps9Ai-626NkcZS
lbsc-8h6DwL0snOPBZdmLpMsoMEdqsLkL_CQWJHcRXpIiXmnX2WFqQ8SYN6gKdaVYOCYAyM8MAeMRNvwV5Nf2Mrcx2rw6u4KqtpwOOLeYbacruMYdUuAtsnMYUJMGNwdT0K1tZGQc8B08Dr9wuF7PIRQ3maOUqa8LUd50Zx5Ru
Ma2oYPx2d0e0GiOeVLmQKqc9yWPZuqVtXOokccceMA73qPI5McVL578Qc5DgMhIbSNwdWMafK8IEQOiQSztV8OnHlwYp5uS9g5ImEv5I0Ufe4QOXKlWMoWlMbzry45EaVyLo2xwincc8HuO4QWc5ROLALwyXIbmWOIrPSMdLym
XcqueJaeUONsNZwQgm6yUj4UMY-ZwC3I4nu9R5BqCVaT29ybFu984pmOvbQEOkrY2o9rs-Uub5oUoYdwJconk68btGLKMymUp432VJobMTa6JoO3nmCP20Z0RTKdoZ1qM0IXt5MIyMWmZ6sv6HDrN-NQdDGPVOJoRBqEYYKbUq
g_rxAVZYkEVNZ4CoR5ykjK6iaY1pCuW9N2WN7azIUnolsWpsZ8JTsA4uNcWgNsY5OUM3yEJu5UALLcAEoYbXOPMXySU4dJ6QlslqH0uUYFRrMAK_n5eHaMLgPX8f-ngcGkQ0okW3S4_sJMMhkNzrWqakcUec4nNSqfsg2gs64s
X1MQu0_42-X7Z5Wadovy1D4toDaLjIS4tnk0qqt2Lmsl-8T5CuGv5ToIVXb4ancYcGl5Qs6O59s3EqwQZfGXYIurSMOS6YeMGHnoUXd02CT5Dm4rbnmUkJLwUmHKkTutUOMzqASYbcnaaMcjSXw5jEVncTQhk63YOA1NwtLMQk
ZEZQyXLq6wkJ6egH-63uYMb1qHies8L6r_iaTMe4NXaCGUsdQEOW0rgkA6kULsNPIX3JY6XDJK8BDbEeF5rLWVUtCkZ2qRQPK1meIarNK7SsAe0CaKgf8LxyOoedify6fMa_rmyL8YoGIxOB2KB41-Z2HxyEs5OeNwrH8L0bZA
Pa1igNzmWwswstao0cFCOusZWXmXnONWapcCSr6OUJpLQcOMZmm_rVaS5tIoGecomMBNkGRRK8gLM3L0Jze1AKas6-ZoNIONicRUm7t66ursyeWtMgidMc0yGGt1eRjpNebKcjI7xcRQQTKLKFJ68cVat3eUaHHWZO3heEHqna
lbMCGNpHXeLvsfmTY6NuOOrbIWp1eKWBY_yOBt0serNP8lcMfeIMIGmOM7BkQYpy6YwLmkOregA9q5BYPjN--NQNioRdm92YErA8KpMbKU7K8MGgsS2eC6rcCC8jGXB3iWUHKv2KQovaQ4HksdFLjsLt82uks6Xs2YqwaQXuE-
PKGfIMWn6KhuMhGbfogAW_boQSMMG-NOaPePPbBkOYsRyYmrXsPjouOSAdC6Nh1voOAbAiOX25CRNpEgP_ufqT58L4M5dzCILr2qU1JIgIYH9cPPbdeLTd0gkq6a-IUsa8NwYgMPbrW2VD1m0N87J6NmccuVaLuoQv3n-IipKW
o-MsWPpZBOFE5seOiX2YelsVUPxrCOZ2c-UclMaeCN5AEOkcFI1pqyyQXpa85T4k4aoaKwPGnXud65dsPw0a0TPtH-KEHToO2WiqntMkqUtJrMKt5DQZLroMPGqDQZoZmkYLryAbU5OmrR6DIW4JK6aQ6RmTJrZcSDcr0JGN3g
3Z4yCbgJKotkbsUlgNmOn2MmIof6rcQOelQpssIkYU3HyTEd5KRMKIUtSdHKTis-cYDJwkWjJBuOrO8wKd4zaQO32gQFL8qJ753UZlI7ao-MwstEc20UK32gK_5SINW6XYH4Nc6tVMOYX8nZoRtd-YKmc1ILG7AoKzNK8U8r2e
YjJ6umNMmSUEKU8Jgs5EO46YmQU7D8N2NU8FQqqib_IUeLddEmIpOdGNj6xkY_mtYHXbJYX9sNeJxb3EgecguOH6duXgp5cT_Y-qPXmMWSH6L8ZicPSDXr0KZKMWcXXW_iOCNJQMUMiGOxrI4LX610kpcxYSLOeUS1aEgN-3BA
PO8sqQ35NOUz2swNQakcF1sQsY16p69u66-ec5g60ObgCTvXmg7oqs8UdIiSQ-qxCRI2feEatfodT71QN_JX8IzrOullbTaJwe7aVVqyEKl8CeFa4T02Qqtys6M4A4RaZoOz7qOSqcpOau4tqNX0qUjlMc4JrcPqIB6FIG6L4M
TvY7EQuIWCMvr7K8C6IiNK39yZbZwilb6mILbMN2R9atMQ9HWAKFbvQ2BMA4UXZBIYnpm22CcdWUJ7B6nqMn-K_s5qI0LP4UPXKkPDIIQGwr9KRsdQodlM1idAZz8tF7AeZ3nhk98LDgL6Z-6QP75-YoZgofU71qS0ZVo5bKSO
aRcVqegcOqR_ZLO6oqssOroa0XonRwJ53U-OU0ws8j53mLwc7YMnJQo4ULV4Qj7TKHLs9WU5nyYqXcCaJ37CiXSHk4Mf5_ecuMUIOZrTc1Trt6QjX-2QpKlqH678iJeYJ-V13yyAR51w51aeMRrqf2PwtkwF0s4MMO2xWRVsns
VX6Qg5I53cnvscAMEdPcKLc0IKNrYcPJtqijRsWmZUqbA7Oa4oDqLPGjd6kwtYsL0IzsDsR8qhMPjNNC3zLiGLf63CXt1GuKT74Yj4ry-J1LveUmZ3Ubn5vqIIM40fg5Z8VmpByFPcrqWA1eqZGrwINYX7-P2YuuYaYJqsjsqo
YBJk8PY48W4xqvIEgrRWFHOIYoN77GZ044qW54jIdBZCAuC67GPaoiOjHsbeFNsCuIJLDofaby4W_4Z4NmrLUm9czGdsbyuQS3AObZpckZjbD6WdLWmPMsOABVrd2Lbs6KHrsSSMaaUoPN8POIb5dCPieCSNQM-MRSJeCaD6xy
V1avS3s55KX_LOKOu3L-CAqd8ZK6PaWhZLGNIdw2tz71sIVLRa9zLJkR2eeyOVGbaV6HMWOb5ggss6zEkNNMcQLNdcGCbKqYTW-4Y3oX0pYrhAomdPuMv5LieMMS-GRtawMn4Owdhsx8RV45eE8MGqUd6Pkk67gSbm6ZGTwMoQ
Uya0CPquQSS_sHcPC7nUPSOm4OrMmeQ58N4dG6bsUWL7IWI6pwZxb0Ecybze6W4fogl61MUFNvCDib8EMaK5ELKnT2JCLZkd7rWycBsymuUMQAs3MxwRUcuca4GbEJ1NQsYAceCd3siIN7ovYstcFkBnKssPLrGAcn6-mPWdgM
Tg5XG0maviUe2W8L05V0UGY56lDrvGs8NAAFz5MUkackaO-MtGUna6yNCMqiYjsPMRMdT8ZHJ6ANFIcIPrdE-b-pqcPbL0MtJN4EQ3ogmOrYl6Jpmt2YusaEUnZFKQIJRes8bqKKUIl6aJoXAQxoB2Ga5COWGpfkDGsX-UZtFg
pcM6qWKnU4NCIqIaQ3dENQoHoN1czmVXbO4FeuEGexs7ysuckmW8sRaRRpSOX-Le03v6TmMqL1-PEMRQ9B5HWKOeZwRmul6cQa3AUfscau0MRIZ0nnWP38soLgsV8YS79wU1MOSOpqIyb773kLn7iyZRZBwZ9s2YXJaIiSi6vE
5UK-kACsGIgXc72MstXGNK5HKsvco4RrOQEJWLLwPJed-VtnsQL4tyiPzr6CO4sS0sh7NuNnaZUQjnvqNqrkOM1do2b-X06Iep2KUsJigR8dNYakaiyPCu8y1T53osj6JuRTJaUNzJHeMhdJWdl6U-Nh2X6qDNHKdIoHYVtKNI
Udo_u8hLWuQ51dIrQrMYF24OOuu6MeJs6hmjx73yXGKQ0lksZuUo3QsGfOkWOcMIMip6gCQp1Y0i8c38Keb6qaXLluQ4N4OR9e46NgbdCQwd8IXcJNSGnsL2RZYyoLEcsg9wq-0fd5hEUaYb-1HrkSN1sFGa61hsP1JlGJaLCs
IknPgg7c2mUI55STvoMSHPL74RX7N6KobOoN5dBmVYpjYCyakCdnLXqSC6u8NJ6RAPx7hgU7cdys97MENVp0k0DqwWkjtjiMgY5SbBMRGU0pEmDauSKRF6lYdDb5mM7LPwSsMU8UQYwwbZZBEMb7F6O318cRPJPEAJbGSD8rM-
o26r0Q5XZIbH5iO0jLNqGmtziM0sRQT37POLcIHY0m4CYQVubgQ14oYQyOt6PGcL6UK42gHF6SOU-r1GOdqhSMUKxeOWJA67s59sLEo_OCQ5h8Ba6k6X55qyENupOcmLu0SjNoAQsNG-DdM98Zg6T4W-L4gVLYXMU4ZBuTyowM
gZrp4LvMDKGu6E-QHnNcNnolmHO5FYbLnQaOXKRIPe83kVQYToLzL7QLOtqEnZ6bWMRdY2U6KYINKs4KU-HGGPoJHUHRcqW6HLScREdF0hb5kOTn6j0WuMmiJUrcwbz57gDSbQmDxOYqLYteac-YOcN5YPQTo1wqEF6AGXALx2
VAK2KPr3P6N929SRO1ZuBqL9-NtIt6YhLxONMca2ZJ3H0O474OPjObMiUsiwhpsA0KNsJSOu4_4O5KCkUnXmyYDprsYgch0UZ6JuWW6zKYrrqEMZdl6AuLegSEq7cQVpuINQJP6MWoXAlHMh2YyY1OUL4KcLZ5wGMGXFkNLnZg
X8I5eUL5MIZYGcQsFMnkPs32iWp4sSKV3WQJXLTwKV1-YUz2bK3_qyyVR4WEMnKpA86aikV1cXmOg76yQodvUWU4FQRt77Ujcbv-Nb6gMqjMn4dXc3uVN3AqO54JAK8XeCOlYBIUK4mkAlbLCuDtCQRxqH-GOeQWNy3MMMm1Iu
RjZoOPXOACJw8sGOzeTiQr2GYXHsT-OOM7YmpMgYcr31iPNLJeNEHm4XfJ-4FQN3MV32jgRQMKW7Yr8QTh7AKXzGzQTy3XuezMQG1SrNS6L5CiViZcWt76TM475eiMTHzUXbZokoL6CkSMMN-LspACSZG5CVCsjyQHmw2KS5ea
OwchyPl8scNSGzC0vptCMVKcsH1axIQo1OgeMLrGgc6AUKVNtYNSpE-Ibc26S3NriUhIumlE6DeI9tkgGJLQuHa8IyICMMihacg6czs1KU5pm-o87BOUyucAUJ3qCPMaoUqQc7WZCH6CMk6Py6U55QDoudALd4OkLJs5QP9GSU
VmsOUFv5YKh7b-qOnn8IXUMYCMU68-NSHzaiBsYSBJs1oUlaRI8Pqf4P9JB6S7sDMTpMXculd2yWcbjgF-um-UmqAIRTdeSXybyWIq6NIWCMeMiBtbcfPb-YPfJ-8YOrK4jHbaEF9rmC3gb7cO7pe2Qbozmm8L_YPTu6KQ97Ok
VxdxQQpdl0OIq_WHlbS4Fh4mKCUemgBWKkiOXur0u0cJ8P9Y5cXTtb6FabseuUrzUbu666Rr6sQQ4Io0ZU3rkHOM2IeVrx-XJadEqS7A8QQ5O6RD7X884b30i8bCQZ1Mq6Yu6R-ChcO0VE2eEZ9MU6PvpeEODNSUiVc1y1gLVy
JiNtKuGt08c2cTAduWtQS03IMPpWVqbpLtCeeMoUrfcvunc6x6XQKDQMQ6VuVkox21Q4zGMvrRSRNpMStuNMS0HL0eewbVGSc7FgJdOfWb_6n29CrXKV2KJkabKRwStdcUpssD-PAceIRNsrYP9KSEQUL5aAkazUSgMXMM_5_e
R04cmYo4GsRkOqsVNZJuVaInQe9c8aa50UyEScS8N_uc4Mo1TgPkIqIWspcMR_Iy0VPLCkOmt2aVA3jmYVL--Mzu5KQ_pykUpb96WYL2Inzs28534rabAr0gXJHJmOv2ziNxah6Udsj0mKsH2Sw6KEQvJ2qVAHjKgK5X2Tlb3A
37r4-OnMPOUg3zg2uqy2VO4H2T9cYgRnq6yR_Ieyjp6o4Gl61ELLL14ZU4t0FEbP2XiJl4b03z2Mbna8EcMHcaWLH6HstOWN6bCiUqtKKqrLqGL56DCWRsOeg9s5kVx8GURlXZepG5a0K6Nm8YH6V4YabjGPZtlwQCmPeag6w-
K3n02TxoWKUlpfUMXoAaR93HGRIppUTtb0AZqZP2Ka5bcXAnVEWMY6UdK6SYTl1-2RxcpQPk2AiLf4AgspdHgVuZqumncayOIOSCPp4NKn8sbwTg7ZAUrt6YT_JMKWTaWYRKKo8Q7tD0JRcbgMvLfyOVJwIWCabygy74smUci6
Y1pRiP662iLjLLqRicEaVJqLYOk8FaB2bbgoXMkgWA6WkY0nKSPqIIELTJtWJRHQKOn6fCk96b8P2rbiNtKPsfxsnWU-KGeYzaamDfKvcUw3cUdlcZKhMMZuRBIUgRu4CAY3nCK5caYUOkengBdbgMcUXGcbx5bckBMsKb96tW
N70SqP5Op6OqsLulq6iocmbqARhK2WrJrymRwd44DnbH8JcYgOTD6lGXBLQoWkJSaNqt1cuDMwqKfsjiMmNA2L8HBIV6czOcX0nOiSd4QNd1PgViXkkV-rtWW97bCTkb8Sg0r_MOD34SGfLVqtIsuwKTtciVcYcyOiWKwUasoK
WyK46SxsO0hJM4al5dFCebsbiO_LUKd9ct81uLRkFpcdsdt6d2drnAitBrqoGJ8FWR92kyOPsV6GPMD2URIg0QLY66RiI_gqQ5iyfS5VkHYKnSVXKtOVrbwYOL4uGcdckwRNIoSZK3daV0ryqbSI0A9i5Z6RDdauNBYl6XVt4c
V6MP2WGIoWPUOiyMes2wWoKJgS5pSqPs0i-QMJVMCsrB-ezdJUXVLVgN7YU4QGdgO3450mb_r_OT-psgRMph6dY6jmVmqSMXPJdwnGsGIL-XkMn_LjqFGtNoEhM8CD1awinWN8AeZcAgp3dsgQrND2VM4kuYWZZs29r4mVkXL8
ZK5t8hus0MfwbVAPqnzAUkK_aUZZSymnMoqUSasOT_4S8PHnFKpVrCyOncpsVoYgaFm5-MsO6QEYL5uuNg3wCr_rLyQX4GATy7Po5baLacHrkc3EsIQVoclQY8asesJskg0srIERIZWQR0IYwL95cuHwdooP1JQqKyu82KdM3k
PwuJyT-NdKRYZuGJNdgAXd5xgMZNQaK-1baRT3BgRhNW4NabTQOUHfoR27hKK7cp-mw6tOE35i6Z30z4QsZ9CtfcHYoT71wM6dVwVvKBKCZs6kpScsiPv7HaWUqA4VUqaIQZnHasit2gDXrgCLasHMEsr_gRI1P4qGsjwRO3ys
OLeiqKELNkLxs1s0FrP0ZNbeSPpo6Eawc0Kr2cDCNZq1US5ZpWJLsNkr2tyQP4pXOXW0T86mb2UYsYXmp0sC2PHNxillL7sP08JUH_8HGK2ZSQZaMk0hZ6nyPmqzuHEbRsDr4lYc4sX-qCcuyWVbc8J1ryidh5e2QuYekkfbbA
UYZIQfBsAoR44BAMR04iTGcTEWdrBmSbt0yRd7ICMw70GYabsGf9tTOTpbZsPd6DyKEMF0XgHr8QWJOAbbLzwh_MdyLUq3-PXLOKIKLb4K6r9uJ70rKN7MuYMv4K2UiZwgUzoWmN0nhQBz6p6Mk72qRMeIac5rQAYcZC0gAcVW
9LLJobkN0QNpIDY8C5WykN5myOi3b-U-ayI94qZUJXbywXUuRUXc1B8R-J8W4hs00WxrN27Rb50MTcm-YH45ALX1fGr6s04XZ4mSVbo-KOduSyC1L32AJbZ-0q5L2LwryaPr8TqLLNjQQTa90P_GJATorCuUJcTmODrmeMz8I4
N7NQAQ9d18V4ptahlMuGNRJaUQU7M4Btre2EN5C6Wbp5YYAZe0VsZQsEhdJARjMJCSLMWsSKs6yO2JkWXtaXcqJcmkRIIGqNO3JAPquEmPr3nEuo6ZYnbcjUaCqhaSB8rsU0KjY0qbiAlHMv4Ic4zgPkO7uUptsKVsq5AQebGs
imMmMUppoEUd2pWNu8imYjH4gWHHJ6O57DcNWLb0klrv4PNnTg62s2sMYp2sUWcxe7aqiAOQ1CwQatWKX_MQyTlnk00AqRMaIpXeMuHxcJW436IQLYiiysZsVEaPIWkbwiWPpoYBI4sabBcb2jeMgaU5qIoPpbYiLyteEZ1JVk
cc3qwCvrje16qcEOdNDAoi6BQYTLOegLMjYQa2IKWzoUSZDrNCV_p4cEdrUMYoL3ca_raAJAN84PKNcMS96T2U4K16RaaauXM0PeX_cssLh85YVrN9imStBYeF6dyPiLcQQyazkPvZV871rUMY6Znuuk6_-UhKZuQiJ-i8mKk4
PyXKyVhYsmqQ6qWJabPU52rdoSz6cAiScu6XQrpUTsYPaNTcUGUfLOWZN5-iPmoy-QNI08azLSkQy278QinawV7ozIdts4UMgNqYTut3-GErYYb8bz4UjoZ6OfIK4Vicxy9u5duRuoKisedjwP6OFoNLsms61Kf-sNcTIYYafu
Zvn7eIzLd22F4gGZhZWQQZHt0XPZwGZb6bCnEMpCJpJ80QrqIgN5d5QKlsxS3-62iMTXeIYP5EWpjd8cVO3zuX35eSO5cIslR68qc5cQMOuIpkDTbMWB8bAaUQKpUVW1-WN4KeSXJseKN71dWX9pmgVbJpEP7oP8gq6eUd6mjM
u7u2GRoI7agCN4oFocoSU4XMyS03jaVtZyC
]]
local LEAF, PALM, ROUGH = "rbxassetid://131985179606788", "rbxassetid://86989180507805", "rbxassetid://129339459957618" -- Trees31, Palms
local PID = { "ot1", "op1", "op2", "dl1", "dl2", "dl3" }
local NEAR = { dl1 = "dl_rain", dl2 = "dl_broad", dl3 = "dl_palm" }
local FARS = { "df_rain", "df_broad", "df_palm" }
-- the far look for a full street tree, against the light one it was made for
local GROW = { [0] = { 1.8, 1.2 }, [1] = { 0.9, 0.93 }, [2] = { 0.95, 1.24 } }
local B64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local VAL = {}
for i = 1, 64 do VAL[string.byte(B64, i)] = i - 1 end
local function fields(s, at, widths)
	local out, k, have, acc = {}, at, 0, 0
	for i, w in widths do
		while have < w do
			acc = acc * 64 + VAL[string.byte(s, k)]
			have = have + 6
			k = k + 1
		end
		local f = 2 ^ (have - w)
		out[i] = math.floor(acc / f)
		acc = acc % f
		have = have - w
	end
	return out
end
local function enc(n, k)
	n = math.floor(n + 0.5)
	local s = ""
	for _ = 1, k do
		local d = n % 64
		s = string.sub(B64, d + 1, d + 1) .. s
		n = (n - d) / 64
	end
	return s
end
local function trees()
	local s, out = string.gsub(TREES, "%s", ""), {}
	for i = 1, #s, 8 do
		local f = fields(s, i, { 12, 13, 3, 2, 6, 6, 5 })
		table.insert(out, { x = X0 + f[1], z = Z0 + f[2], near = f[3] + 1, far = f[4] + 1, r = f[5] / 32, h = f[6] / 32, yaw = f[7] / 32 * 2 * math.pi })
	end
	return out
end
local function pieces()
	local out = {}
	for row in string.gmatch(PIECES, "[^\n]+") do
		local n = {}
		for v in string.gmatch(string.match(row, "^%S+ (.+)$"), "%-?%d+%.?%d*") do table.insert(n, tonumber(v)) end
		out[string.match(row, "^%S+")] = { tris = n[1], mid = V(n[2], n[3], n[4]), size = V(n[5], n[6], n[7]) }
	end
	return out
end
local function town() return workspace.Yangon1to1.Landmarks:FindFirstChild("DalaTown33") end
local function far() return workspace.Yangon1to1:FindFirstChild("Green") and workspace.Yangon1to1.Green:FindFirstChild("Far") end
local function oldTrees()
	local out = {}
	for _, p in town() and town():GetDescendants() or {} do if p:IsA("BasePart") and p.Name == "Tree" then table.insert(out, p) end end
	return out
end
function T.say() return T.st end
function T.count()
	local J, by, ft = pieces(), {}, 0
	for _, t in trees() do
		by[t.near] = (by[t.near] or 0) + 1
		ft = ft + J[FARS[t.far]].tris
	end
	local o = {}
	for i, pid in PID do table.insert(o, pid .. " " .. (by[i] or 0)) end
	local s = string.gsub(GONE, "%s", "")
	return string.format("near trees: %s; far only %d; %d far looks, %d triangles; old trees that go: %d", table.concat(o, ", "), by[8] or 0, #trees(), ft, #s / 5)
end
function T.check()
	local tp, lost = RS.YgnKit.Templates, {}
	for _, n in { "OKA_ot1", "OKA_ot1v2", "OKA_op1", "OKA_op2" } do
		local q = tp:FindFirstChild(n)
		if not (q and q:GetAttribute("S") and q:GetAttribute("C")) then table.insert(lost, n) end
	end
	local d = RS.YgnKit:FindFirstChild("Data_Dala")
	return string.format("DalaTown33 in: %s, old trees standing %d; templates missing: %s; Green.Far %s; Data_Dala %s (must be LOAD=300); in now: %s; stored old trees: %s", tostring(town() ~= nil), #oldTrees(),
		#lost == 0 and "none" or table.concat(lost, " "), tostring(far() ~= nil), d and string.match(d.Meta.Value, "LOAD=%d+") or "not in", tostring(RS.YgnKit:FindFirstChild(DATA) ~= nil), tostring(SS:FindFirstChild(STORE) ~= nil))
end
local function out()
	local n = 0
	local g = far()
	for _, f in { g and g:FindFirstChild(FAR) or false, RS.YgnKit:FindFirstChild(DATA) or false } do if f then f:Destroy() n = n + 1 end end
	for _, k in { "dl1", "dl2", "dl3" } do
		local q = RS.YgnKit.Templates:FindFirstChild("OKA_" .. k)
		if q then q:Destroy() n = n + 1 end
	end
	return n
end
function T.undo()
	local n, back, st = out(), 0, SS:FindFirstChild(STORE)
	local home = town()
	if st and home then
		for _, p in st:GetChildren() do
			local c = p:GetAttribute("Home") or "Cell"
			local f = home:FindFirstChild(c)
			if not f then
				f = Instance.new("Folder")
				f.Name = c
				f.Parent = home
			end
			p:SetAttribute("Home", nil)
			p.Parent = f
			back = back + 1
		end
		st:Destroy()
	end
	T.st = "not started"
	return n .. " new things out, " .. back .. " old trees back"
end
function T.clean()
	local st = SS:FindFirstChild(STORE)
	if not st then return "nothing stored" end
	local n = #st:GetChildren()
	st:Destroy()
	return n .. " old trees thrown away"
end
-- which way round the upload left the meshes
local function turnOf(p)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent)
	local sum, area, lo, hi = 0, 0, 1e9, -1e9
	for _, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = em:GetPosition(v[1]), em:GetPosition(v[2]), em:GetPosition(v[3])
		local w = (b - a):Cross(c - a).Magnitude
		sum = sum + (a.X + b.X + c.X) / 3 * w
		area = area + w
		lo, hi = math.min(lo, a.X, b.X, c.X), math.max(hi, a.X, b.X, c.X)
	end
	em:Destroy()
	local lean = (sum / area - (lo + hi) / 2) / (hi - lo)
	if math.abs(math.abs(lean) - 0.0793) > 0.02 then return nil end
	return (lean > 0) == false and 0 or 180
end
local function run(id)
	local J, pack = pieces(), nil
	for try = 1, 6 do
		local ok, r = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok then pack = r break end
		task.wait(4 * try)
	end
	if not pack then T.st = "nothing changed: the model does not load" return end
	local mesh = {}
	for _, p in pack:GetDescendants() do if p:IsA("MeshPart") then mesh[p.Name] = p end end
	for n in J do if not mesh[n] then T.st = "nothing changed: no mesh " .. n return end end
	local turn = turnOf(mesh["df_palm"])
	if not turn then T.st = "nothing changed: df_palm has another shape than the file" return end
	local flip = CFrame.Angles(0, math.rad(turn), 0)
	out()
	local tint = Color3.fromRGB(186, 198, 180) -- (the middle of KD.LEAF, the kit's four greens: one green = one draw call a kind)
	local function dress(p, palm, color)
		for _, x in p:GetChildren() do x:Destroy() end
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.TextureID, p.Transparency = true, false, false, false, "", 0
		p.Material, p.Color, p.DoubleSided = Enum.Material.Plastic, Color3.fromRGB(255, 255, 255), palm
		p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		local a = Instance.new("SurfaceAppearance")
		a.ColorMap, a.RoughnessMap, a.AlphaMode, a.Color = palm and PALM or LEAF, ROUGH, Enum.AlphaMode.Transparency, color
		a.Parent = p
		return p
	end
	-- near templates
	for pid, n in NEAR do
		local p = dress(mesh[n]:Clone(), pid == "dl3", Color3.fromRGB(255, 255, 255))
		p.Name, p.Size, p.CastShadow = "OKA_" .. pid, J[n].size, true
		p:SetAttribute("S", J[n].size)
		p:SetAttribute("C", J[n].mid)
		p:SetAttribute("R", flip)
		p.Parent = RS.YgnKit.Templates
	end
	local master = {}
	for i, n in FARS do
		master[i] = dress(mesh[n]:Clone(), i == 3, tint)
		master[i].CastShadow = false
	end
	-- old trees: found by their middle
	local want, s = {}, string.gsub(GONE, "%s", "")
	for i = 1, #s, 5 do
		local f = fields(s, i, { 14, 15 })
		local x, z = X0 + f[1] / 4, Z0 + f[2] / 4
		local k = math.floor(x / 8) .. "_" .. math.floor(z / 8)
		want[k] = want[k] or {}
		table.insert(want[k], { x, z })
	end
	local st, moved = SS:FindFirstChild(STORE), 0
	if not st then
		st = Instance.new("Folder")
		st.Name, st.Parent = STORE, SS
	end
	for i, p in oldTrees() do
		local x, z, hit = p.Position.X, p.Position.Z, false
		for a = -1, 1 do for b = -1, 1 do
			for _, w in want[math.floor(x / 8) + a .. "_" .. math.floor(z / 8) + b] or {} do
				if math.abs(w[1] - x) < 0.4 and math.abs(w[2] - z) < 0.4 then hit = true end
			end
		end end
		if hit then
			p:SetAttribute("Home", p.Parent.Name)
			p.Parent = st
			moved = moved + 1
		end
		if i % 200 == 0 then T.st = "old trees " .. i task.wait() end
	end
	local ground = RaycastParams.new()
	ground.FilterType, ground.IgnoreWater = Enum.RaycastFilterType.Include, true
	ground.FilterDescendantsInstances = { workspace.Terrain }
	local g, list, tiles, n = Instance.new("Folder"), trees(), {}, 0
	g.Name = FAR
	for i, t in list do
		local y = GY
		if t.z <= SAFE then
			local r = workspace:Raycast(V(t.x, 60, t.z), V(0, -90, 0), ground)
			y = r and r.Position.Y or GY
		end
		if y > 6 then
			local ti, tj = math.floor(t.x / 256), math.floor(t.z / 256)
			local key, k = ti .. "_" .. tj, t.near <= 3 and GROW[t.near - 1] or { 1, 1 }
			local a, b = k[1], k[2]
			if t.near == 1 and t.far == 2 then a, b = 1.55, 1.42 end
			local j = J[FARS[t.far]]
			local s3 = V(t.r * a, t.h * b, t.r * a)
			local p = master[t.far]:Clone()
			p.Name, p.Size = "OKF_" .. FARS[t.far], j.size * s3
			p.CFrame = CFrame.new(t.x, y - 0.2, t.z) * CFrame.Angles(0, t.yaw, 0) * CFrame.new(j.mid * s3) * flip
			p.Parent = g
			n = n + 1
			if t.near <= 6 then
				p:SetAttribute("T", "S" .. key)
				tiles[key] = tiles[key] or {}
				table.insert(tiles[key], "Q" .. enc(t.near - 1, 2) .. enc((t.x - ti * 256 + 16384) * 500, 4) .. enc((y - 0.2 + 200) * 200, 3) .. enc((t.z - tj * 256 + 16384) * 500, 4)
					.. enc(t.yaw / (2 * math.pi) * 262144, 3) .. enc((t.r - 0.1) * 50000, 3) .. "0" .. enc((t.h - 0.05) * 5000, 3) .. enc((t.r - 0.05) * 5000, 3))
			end
		end
		if i % 150 == 0 then T.st = "trees " .. i .. " of " .. #list task.wait() end
	end
	g.Parent = far()
	local d = Instance.new("Folder")
	d.Name = DATA
	local function str(name, value) local v = Instance.new("StringValue") v.Name, v.Value, v.Parent = name, value, d end
	str("Meta", "TILE=256\nLOAD=300\nPIDS=" .. table.concat(PID, " ") .. "\nCODES=TRE\n")
	for key, rows in tiles do str(key, table.concat(rows)) end
	d.Parent = RS.YgnKit
	T.st = "DONE: " .. n .. " new trees, " .. moved .. " old ones stored. " .. T.count()
end
function T.go(id)
	if not town() then return "nothing changed: DalaTown33 is not in" end
	if not far() then return "nothing changed: no Yangon1to1.Green.Far" end
	if SS:FindFirstChild(STORE) then return "already in: T.undo() first" end
	T.st = "started"
	task.spawn(function()
		local ok, e = pcall(run, id)
		if not ok then T.st = "FAILED: " .. tostring(e) .. " (T.undo() takes out what is there)" end
	end)
	return "started, read T.say()"
end
return T
