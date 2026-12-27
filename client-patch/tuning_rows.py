"""The balance numbers: one row per spell effect (tuning.py explains the columns). A Python file, because patch night
rebuilds the client patch when a .py file here changes."""
ROWS = """\
spell,effect,points,roll,per_level,was,group
1464,0,12,,1.56,9,Slam
1465,0,29,,2.6,22,Slam
1466,0,20,,2.08,15,Slam
2643,1,222,,,100,Multi-Shot
2948,0,66,16,1.125,53,Scorch
3044,0,13,,,10,Shots
5676,0,38,10,0.875,30,Searing Pain
6789,0,366,,3.3,244,Death Coil
8444,0,96,21,1.375,77,Scorch
8445,0,125,26,1.625,100,Scorch
8446,0,166,34,1.875,133,Scorch
8820,0,42,,3.12,32,Slam
10205,0,202,39,2.125,162,Scorch
10206,0,250,50,2.375,200,Scorch
10207,0,291,54,2.625,233,Scorch
11070,0,5,,,3,Talent
11604,0,56,,3.64,43,Slam
11605,0,103,,4.16,79,Slam
12289,0,17,,,5,Weak pieces
12473,0,10,,,6,Talent
12668,0,34,,,10,Weak pieces
14162,0,10,,,7,Weak pieces
14162,1,10,,,7,Weak pieces
14163,0,20,,,14,Weak pieces
14163,1,20,,,14,Weak pieces
14164,0,30,,,20,Weak pieces
14164,1,30,,,20,Weak pieces
14278,0,181,,,125,Ghostly Strike
14281,0,29,,,23,Shots
14282,0,45,,,36,Shots
14283,0,81,,,65,Shots
14284,0,114,,,91,Shots
14285,0,156,,,125,Shots
14286,0,198,,,158,Shots
14287,0,250,,,200,Shots
14288,0,12,,,10,Multi-Shot
14288,1,222,,,100,Multi-Shot
14289,0,24,,,20,Multi-Shot
14289,1,222,,,100,Multi-Shot
14290,0,36,,,30,Multi-Shot
14290,1,222,,,100,Multi-Shot
15275,0,8,,,3,Talent
15317,0,15,,,6,Talent
16763,0,15,,,9,Talent
17810,0,5,,,3,Talent
17810,1,2,,,1,Talent
17811,0,10,,,6,Talent
17811,1,5,,,2,Talent
17812,0,15,,,9,Talent
17812,1,7,,,3,Talent
17919,0,74,16,6.25,59,Searing Pain
17920,0,108,24,5,86,Searing Pain
17921,0,152,31,1.875,122,Searing Pain
17922,0,198,39,2.125,158,Searing Pain
17923,0,255,46,2.5,204,Searing Pain
17925,0,478,,3.9,319,Death Coil
17926,0,600,,4.5,400,Death Coil
18119,1,6,,,3,Weak pieces
18120,1,12,,,6,Weak pieces
18827,0,15,,,5,Talent
18829,0,30,,,10,Talent
19434,0,6,,,5,Aimed Shot
19434,2,195,,,150,Aimed Shot
19464,0,17,,,7,Weak pieces
19465,0,34,,,14,Weak pieces
19466,0,50,,,20,Weak pieces
20900,0,46,,,35,Aimed Shot
20900,2,195,,,150,Aimed Shot
20901,0,72,,,55,Aimed Shot
20901,2,195,,,150,Aimed Shot
20902,0,117,,,90,Aimed Shot
20902,2,195,,,150,Aimed Shot
20903,0,143,,,110,Aimed Shot
20903,2,195,,,150,Aimed Shot
20904,0,195,,,150,Aimed Shot
20904,2,195,,,150,Aimed Shot
23695,0,50,,,15,Weak pieces
25241,0,136,,4.68,105,Slam
25242,0,182,,5.2,140,Slam
25294,0,48,,,40,Multi-Shot
25294,1,222,,,100,Multi-Shot
26679,0,11,21,,9,Deadly Throw
26803,0,23,21,,19,Deadly Throw
26804,0,48,21,,39,Deadly Throw
26805,0,73,21,,59,Deadly Throw
27019,0,341,,,273,Shots
27021,0,72,,,60,Multi-Shot
27021,1,222,,,100,Multi-Shot
27065,0,266,,,205,Aimed Shot
27065,2,195,,,150,Aimed Shot
27073,0,336,61,2.875,269,Scorch
27074,0,381,71,3.125,305,Scorch
27210,0,304,56,3,243,Searing Pain
27223,0,778,,5.1,519,Death Coil
30459,0,338,64,3.5,270,Searing Pain
31695,0,-50,,,-100,Round four
31710,0,-100,,,-200,Round four
31711,0,-150,,,-300,Round four
34120,0,38,,,15,Steady Shot
34120,2,195,,,80,Steady Shot
35395,1,108,,,90,Crusader Strike
35446,0,8,,,4,Weak pieces
35448,0,14,,,7,Weak pieces
35449,0,20,,,10,Weak pieces
42858,0,401,74,3.25,321,Scorch
42859,0,470,86,3.875,376,Scorch
45902,1,60,,,40,Blood Strike
46501,1,60,,,40,Blood Strike
46502,1,60,,,40,Blood Strike
46503,1,60,,,40,Blood Strike
46504,1,60,,,40,Blood Strike
46505,1,60,,,40,Blood Strike
46506,1,60,,,40,Blood Strike
47474,0,286,,5.72,220,Slam
47475,0,325,,6.24,250,Slam
47814,0,369,69,5.125,295,Searing Pain
47815,0,429,79,6,343,Searing Pain
47859,0,1005,,6,670,Death Coil
47860,0,1185,,7.5,790,Death Coil
48673,0,100,28,,81,Deadly Throw
48674,0,155,46,,126,Deadly Throw
49044,0,503,,,402,Shots
49045,0,615,,,492,Shots
49047,0,108,,,90,Multi-Shot
49047,1,222,,,100,Multi-Shot
49048,0,266,,,120,Multi-Shot
49048,1,120,,,100,Multi-Shot
49049,0,448,,,345,Aimed Shot
49049,2,195,,,150,Aimed Shot
49050,0,530,,,408,Aimed Shot
49050,2,195,,,150,Aimed Shot
49051,0,52,,,21,Steady Shot
49051,2,208,,,85,Steady Shot
49052,0,77,,,31,Steady Shot
49052,2,220,,,90,Steady Shot
49175,0,10,,,5,Weak pieces
49926,1,60,,,40,Blood Strike
49927,1,60,,,40,Blood Strike
49928,1,60,,,40,Blood Strike
49929,1,60,,,40,Blood Strike
49930,1,60,,,40,Blood Strike
50031,0,20,,,10,Weak pieces
50783,1,130,,,100,Slam
51456,0,30,,,15,Weak pieces
53295,0,2,,,1,Weak pieces
53296,0,4,,,2,Weak pieces
53297,0,5,,,3,Weak pieces
53563,0,40,,,25,Beacon of Light
54274,0,-5,,,-10,Whole builds
54274,1,-5,,,-10,Whole builds
54276,0,-10,,,-20,Whole builds
54276,1,-10,,,-20,Whole builds
54277,0,-15,,,-30,Whole builds
54277,1,-15,,,-30,Whole builds
55050,1,65,,,50,Heart Strike
55103,1,65,,,50,Heart Strike
55258,1,65,,,50,Heart Strike
55259,1,65,,,50,Heart Strike
55260,1,65,,,50,Heart Strike
55261,1,65,,,50,Heart Strike
55262,1,65,,,50,Heart Strike
56228,1,15,,,10,Weak pieces
56333,1,5,,,2,Talent
56333,2,5,,,2,Talent
56336,1,10,,,4,Talent
56336,2,10,,,4,Talent
56337,1,15,,,6,Talent
56337,2,15,,,6,Talent
56641,0,23,,,9,Steady Shot
56641,2,183,,,75,Steady Shot
56832,1,50,,,20,Weak pieces
57306,0,110,,,45,Steady Shot
57306,2,233,,,95,Steady Shot
57307,0,264,,,108,Steady Shot
57307,2,244,,,100,Steady Shot
57308,0,482,,,198,Steady Shot
57308,2,257,,,105,Steady Shot
57309,0,615,,,252,Steady Shot
57309,2,268,,,110,Steady Shot
57755,0,30,,,12,Heroic Throw
58368,0,25,,,10,Weak pieces
60103,0,165,,,100,Lava Lash
63249,0,5,,,3,Weak pieces
81217,0,15,,,8,Weak pieces
81512,0,6,,,4,Affected targets
84025,0,4,,,2,Critical
84027,0,10,,,2,Brutal
84029,0,4,,,2,Accrual
84030,0,6,,,3,Focused
84036,0,4,,,2,Powerful
84537,0,3,,,1,Weak damage of two schools
84537,1,3,,,1,Weak damage of two schools
84538,0,3,,,1,Weak damage of two schools
84538,1,3,,,1,Weak damage of two schools
84539,0,3,,,1,Weak damage of two schools
84539,1,3,,,1,Weak damage of two schools
84540,0,3,,,1,Weak damage of two schools
84540,1,3,,,1,Weak damage of two schools
84541,0,3,,,1,Weak damage of two schools
84541,1,3,,,1,Weak damage of two schools
84542,0,3,,,1,Weak damage of two schools
84542,1,3,,,1,Weak damage of two schools
84543,0,3,,,1,Weak damage of two schools
84543,1,3,,,1,Weak damage of two schools
84544,0,3,,,1,Weak damage of two schools
84544,1,3,,,1,Weak damage of two schools
84545,0,3,,,1,Weak damage of two schools
84545,1,3,,,1,Weak damage of two schools
84546,0,3,,,1,Weak damage of two schools
84546,1,3,,,1,Weak damage of two schools
84547,0,3,,,1,Weak damage of two schools
84547,1,3,,,1,Weak damage of two schools
84548,0,3,,,1,Weak damage of two schools
84548,1,3,,,1,Weak damage of two schools
84549,0,3,,,1,Weak damage of two schools
84549,1,3,,,1,Weak damage of two schools
84550,0,3,,,1,Weak damage of two schools
84550,1,3,,,1,Weak damage of two schools
84551,0,3,,,1,Weak damage of two schools
84551,1,3,,,1,Weak damage of two schools
84552,0,3,,,1,Weak damage of two schools
84552,1,3,,,1,Weak damage of two schools
84553,0,3,,,1,Weak damage of two schools
84553,1,3,,,1,Weak damage of two schools
84554,0,3,,,1,Weak damage of two schools
84554,1,3,,,1,Weak damage of two schools
84555,0,3,,,1,Weak damage of two schools
84555,1,3,,,1,Weak damage of two schools
84556,0,3,,,1,Weak damage of two schools
84556,1,3,,,1,Weak damage of two schools
84557,0,3,,,1,Weak damage of two schools
84557,1,3,,,1,Weak damage of two schools
86010,0,-400,,,-200,Hasty
86012,0,-10,,,-5,Concentrated
86027,0,4,,,2,Powerful
86032,0,4,,,2,Critical
86039,0,10,,,2,Brutal
86047,0,6,,,3,Focused
86131,0,4,,,2,Powerful
86136,0,4,,,2,Critical
86143,0,10,,,2,Brutal
86151,0,6,,,3,Focused
86157,0,4,,,2,Powerful
86162,0,4,,,2,Critical
86169,0,10,,,2,Brutal
86177,0,6,,,3,Focused
86235,0,4,,,2,Powerful
86240,0,4,,,2,Critical
86244,0,-1000,,,-500,Hasty
86246,0,-10,,,-5,Concentrated
86247,0,10,,,2,Brutal
86255,0,6,,,3,Focused
86261,0,4,,,3,Powerful
86266,0,4,,,2,Critical
86272,0,-10,,,-5,Concentrated
86273,0,10,,,2,Brutal
86281,0,6,,,3,Focused
86295,0,-3,,,-1,Quick
86298,0,-10,,,-5,Concentrated
86324,0,-10,,,-5,Concentrated
86350,0,-10,,,-5,Concentrated
86376,0,-10,,,-5,Concentrated
86391,0,4,,,2,Powerful
86396,0,4,,,2,Critical
86399,0,-3,,,-1,Quick
86402,0,-10,,,-5,Concentrated
86403,0,10,,,2,Brutal
86410,0,4,,,2,Accrual
86411,0,6,,,3,Focused
86428,0,-10,,,-5,Concentrated
86437,0,6,,,3,Focused
86454,0,-10,,,-5,Concentrated
86463,0,6,,,3,Focused
86480,0,-10,,,-5,Concentrated
86488,0,4,,,2,Accrual
86489,0,6,,,3,Focused
86495,0,4,,,2,Powerful
86500,0,4,,,2,Critical
86503,0,-3,,,-1,Quick
86506,0,-10,,,-5,Concentrated
86507,0,10,,,2,Brutal
86515,0,6,,,3,Focused
86558,0,-10,,,-5,Concentrated
86566,0,4,,,2,Accrual
86567,0,6,,,3,Focused
86573,0,4,,,2,Powerful
86578,0,4,,,2,Critical
86581,0,-3,,,-1,Quick
86584,0,-10,,,-5,Concentrated
86585,0,10,,,2,Brutal
86592,0,4,,,2,Accrual
86593,0,6,,,3,Focused
86608,0,-800,,,-400,Hasty
86636,0,-10,,,-5,Concentrated
86677,0,4,,,2,Powerful
86682,0,4,,,2,Critical
86685,0,-3,,,-1,Quick
86686,0,-660,,,-330,Hasty
86688,0,-10,,,-5,Concentrated
86689,0,10,,,2,Brutal
86697,0,6,,,3,Focused
86714,0,-10,,,-5,Concentrated
86766,0,-10,,,-5,Concentrated
86818,0,-10,,,-5,Concentrated
86844,0,-10,,,-5,Concentrated
86870,0,-10,,,-5,Concentrated
86896,0,-10,,,-5,Concentrated
86920,0,-3000,,,-1500,Hasty
86922,0,-10,,,-5,Concentrated
86948,0,-10,,,-5,Concentrated
86974,0,-10,,,-5,Concentrated
86997,0,-3,,,-1,Quick
86998,0,-90000,,,-45000,Hasty
87000,0,-10,,,-5,Concentrated
87024,0,-3000,,,-1500,Hasty
87026,0,-10,,,-5,Concentrated
87052,0,-10,,,-5,Concentrated
87078,0,-10,,,-5,Concentrated
87104,0,-10,,,-5,Concentrated
87112,0,4,,,2,Accrual
87113,0,6,,,3,Focused
87119,0,4,,,2,Powerful
87124,0,4,,,2,Critical
87127,0,-3,,,-1,Quick
87130,0,-10,,,-5,Concentrated
87131,0,10,,,2,Brutal
87139,0,6,,,3,Focused
87153,0,-3,,,-1,Quick
87156,0,-10,,,-5,Concentrated
87165,0,6,,,3,Focused
87180,0,-6000,,,-3000,Hasty
87182,0,-10,,,-5,Concentrated
87190,0,4,,,2,Accrual
87191,0,6,,,3,Focused
87208,0,-10,,,-5,Concentrated
87283,0,-3,,,-1,Quick
87286,0,-10,,,-5,Concentrated
87295,0,6,,,3,Focused
87312,0,-10,,,-5,Concentrated
87336,0,-4000,,,-2000,Hasty
87361,0,-3,,,-1,Quick
87364,0,-10,,,-5,Concentrated
87392,0,-10,,,-5,Concentrated
87400,0,4,,,2,Accrual
87401,0,6,,,3,Focused
87415,0,-3,,,-1,Quick
87418,0,-10,,,-5,Concentrated
87441,0,-3,,,-1,Quick
87444,0,-10,,,-5,Concentrated
87485,0,4,,,2,Powerful
87490,0,4,,,2,Critical
87493,0,-3,,,-1,Quick
87496,0,-10,,,-5,Concentrated
87497,0,10,,,2,Brutal
87505,0,6,,,3,Focused
87522,0,-10,,,-5,Concentrated
87545,0,-3,,,-1,Quick
87548,0,-10,,,-5,Concentrated
87574,0,-10,,,-5,Concentrated
87600,0,-10,,,-5,Concentrated
87634,0,4,,,2,Accrual
87635,0,6,,,3,Focused
87652,0,-10,,,-5,Concentrated
87678,0,-10,,,-5,Concentrated
87701,0,-3,,,-1,Quick
87704,0,-10,,,-5,Concentrated
87730,0,-10,,,-5,Concentrated
87754,0,-48000,,,-40000,Hasty
87756,0,-10,,,-5,Concentrated
87791,0,6,,,3,Focused
87805,0,-3,,,-1,Quick
87808,0,-10,,,-5,Concentrated
87834,0,-10,,,-5,Concentrated
87860,0,-10,,,-5,Concentrated
87894,0,4,,,2,Accrual
87895,0,6,,,3,Focused
87912,0,-10,,,-5,Concentrated
87921,0,6,,,3,Focused
87927,0,4,,,2,Powerful
87932,0,4,,,2,Critical
87939,0,10,,,2,Brutal
87947,0,6,,,3,Focused
87962,0,-1500,,,-750,Hasty
87964,0,-10,,,-5,Concentrated
87990,0,-10,,,-5,Concentrated
88005,0,4,,,2,Powerful
88010,0,4,,,2,Critical
88017,0,10,,,2,Brutal
88025,0,6,,,3,Focused
88042,0,-10,,,-5,Concentrated
88066,0,-10000,,,-5000,Hasty
88083,0,4,,,2,Powerful
88088,0,4,,,2,Critical
88091,0,-3,,,-1,Quick
88092,0,-1000,,,-750,Hasty
88094,0,-10,,,-5,Concentrated
88095,0,10,,,2,Brutal
88103,0,6,,,3,Focused
88143,0,-3,,,-1,Quick
88146,0,-10,,,-5,Concentrated
88155,0,6,,,3,Focused
88172,0,-10,,,-5,Concentrated
88198,0,-10,,,-5,Concentrated
88224,0,-10,,,-5,Concentrated
88232,0,4,,,2,Accrual
88233,0,6,,,3,Focused
88247,0,-3,,,-1,Quick
88250,0,-10,,,-5,Concentrated
88273,0,-3,,,-1,Quick
88276,0,-10,,,-5,Concentrated
88302,0,-10,,,-5,Concentrated
88352,0,-18000,,,-9000,Hasty
88354,0,-10,,,-5,Concentrated
88378,0,-9000,,,-4500,Hasty
88380,0,-10,,,-5,Concentrated
88406,0,-10,,,-5,Concentrated
88429,0,-3,,,-1,Quick
88432,0,-10,,,-5,Concentrated
88441,0,6,,,3,Focused
88458,0,-10,,,-5,Concentrated
88492,0,4,,,2,Accrual
88493,0,6,,,3,Focused
88499,0,4,,,2,Powerful
88504,0,4,,,2,Critical
88511,0,10,,,2,Brutal
88519,0,6,,,3,Focused
88533,0,-3,,,-1,Quick
88536,0,-10,,,-5,Concentrated
88562,0,-10,,,-5,Concentrated
88570,0,4,,,2,Accrual
88571,0,6,,,3,Focused
88585,0,-3,,,-1,Quick
88586,0,-60000,,,-30000,Hasty
88588,0,-10,,,-5,Concentrated
88614,0,-10,,,-5,Concentrated
88640,0,-10,,,-5,Concentrated
88666,0,-10,,,-5,Concentrated
88744,0,-10,,,-5,Concentrated
88785,0,4,,,2,Powerful
88790,0,4,,,2,Critical
88796,0,-10,,,-5,Concentrated
88797,0,10,,,2,Brutal
88805,0,6,,,3,Focused
88848,0,-10,,,-5,Concentrated
88872,0,-660,,,-330,Hasty
88874,0,-10,,,-5,Concentrated
88894,0,4,,,2,Critical
88897,0,-3,,,-1,Quick
88901,0,10,,,2,Brutal
88909,0,6,,,2,Focused
88926,0,-10,,,-5,Concentrated
88967,0,4,,,2,Powerful
88973,0,4,,,2,Critical
88977,0,-300,,,-150,Hasty
88979,0,-10,,,-5,Concentrated
88980,0,10,,,2,Brutal
88988,0,6,,,3,Focused
89005,0,-10,,,-5,Concentrated
89031,0,-10,,,-5,Concentrated
89054,0,-3,,,-1,Quick
89057,0,-10,,,-5,Concentrated
89081,0,-1000,,,-500,Hasty
89083,0,-10,,,-5,Concentrated
89107,0,-2000,,,-1000,Hasty
89109,0,-10,,,-5,Concentrated
89124,0,4,,,2,Powerful
89129,0,4,,,2,Critical
89133,0,-1000,,,-500,Hasty
89136,0,10,,,2,Brutal
89144,0,6,,,3,Focused
89161,0,-10,,,-5,Concentrated
89187,0,-10,,,-5,Concentrated
89202,0,4,,,2,Powerful
89207,0,4,,,2,Critical
89222,0,6,,,3,Focused
89237,0,-10000,,,-5000,Hasty
89263,0,-1000,,,-500,Hasty
89280,0,4,,,2,Powerful
89285,0,4,,,2,Critical
89292,0,10,,,2,Brutal
89300,0,6,,,3,Focused
89332,0,4,,,2,Powerful
89337,0,4,,,2,Critical
89344,0,10,,,2,Brutal
89352,0,6,,,3,Focused
89367,0,-1000,,,-500,Hasty
89410,0,4,,,2,Powerful
89415,0,4,,,2,Critical
89422,0,10,,,2,Brutal
89429,0,4,,,2,Accrual
89430,0,6,,,3,Focused
89523,0,-12000,,,-6000,Hasty
89559,0,4,,,2,Accrual
89560,0,6,,,3,Focused
89577,0,-10,,,-5,Concentrated
89603,0,-10,,,-5,Concentrated
89627,0,-1000,,,-500,Hasty
89655,0,-10,,,-5,Concentrated
89663,0,4,,,2,Accrual
89664,0,6,,,3,Focused
89678,0,-3,,,-1,Quick
89681,0,-10,,,-5,Concentrated
89756,0,-3,,,-1,Quick
89759,0,-10,,,-5,Concentrated
89768,0,6,,,3,Focused
89782,0,-3,,,-1,Quick
89785,0,-10,,,-5,Concentrated
89794,0,6,,,3,Focused
89809,0,-60000,,,-30000,Hasty
89863,0,-10,,,-5,Concentrated
89878,0,4,,,2,Powerful
89883,0,4,,,2,Critical
89886,0,-3,,,-1,Quick
89889,0,-10,,,-5,Concentrated
89890,0,10,,,2,Brutal
89897,0,4,,,2,Accrual
89898,0,6,,,3,Focused
89904,0,4,,,2,Powerful
89909,0,4,,,2,Critical
89913,0,-800,,,-400,Hasty
89915,0,-10,,,-5,Concentrated
89916,0,10,,,2,Brutal
89924,0,6,,,3,Focused
89941,0,-10,,,-5,Concentrated
89964,0,-3,,,-1,Quick
89967,0,-10,,,-5,Concentrated
90095,0,-3,,,-1,Quick
90098,0,-10,,,-5,Concentrated
90113,0,4,,,2,Powerful
90118,0,4,,,2,Critical
90122,0,-1000,,,-500,Hasty
90124,0,-10,,,-5,Concentrated
90125,0,10,,,2,Brutal
90133,0,6,,,3,Focused
90147,0,-3,,,-1,Quick
90150,0,-10,,,-5,Concentrated
90174,0,-6000,,,-3000,Hasty
90202,0,-10,,,-5,Concentrated
90217,0,4,,,2,Powerful
90222,0,4,,,2,Critical
90226,0,-3000,,,-1500,Hasty
90228,0,-10,,,-5,Concentrated
90229,0,10,,,2,Brutal
90237,0,6,,,3,Focused
90254,0,-10,,,-5,Concentrated
90280,0,-10,,,-5,Concentrated
90306,0,-10,,,-5,Concentrated
90321,0,4,,,2,Powerful
90326,0,4,,,2,Critical
90329,0,-3,,,-1,Quick
90332,0,-10,,,-5,Concentrated
90333,0,10,,,2,Brutal
90341,0,6,,,3,Focused
90358,0,-10,,,-5,Concentrated
90366,0,4,,,2,Accrual
90367,0,6,,,3,Focused
90373,0,4,,,2,Powerful
90378,0,4,,,2,Critical
90381,0,-3,,,-1,Quick
90384,0,-10,,,-5,Concentrated
90385,0,10,,,2,Brutal
90393,0,6,,,3,Focused
90399,0,4,,,2,Powerful
90404,0,4,,,2,Critical
90408,0,-660,,,-330,Hasty
90410,0,-10,,,-5,Concentrated
90411,0,10,,,2,Brutal
90419,0,6,,,3,Focused
90436,0,-10,,,-5,Concentrated
90445,0,6,,,3,Focused
90486,0,-1500,,,-750,Hasty
90488,0,-10,,,-5,Concentrated
90514,0,-10,,,-5,Concentrated
90529,0,4,,,2,Powerful
90534,0,4,,,2,Critical
90538,0,-660,,,-330,Hasty
90540,0,-10,,,-5,Concentrated
90541,0,10,,,2,Brutal
90549,0,6,,,3,Focused
90564,0,-24000,,,-12000,Hasty
90566,0,-10,,,-5,Concentrated
90590,0,-3000,,,-1500,Hasty
90826,0,-10,,,-5,Concentrated
90850,0,-1200,,,-600,Hasty
90852,0,-10,,,-5,Concentrated
90904,0,-10,,,-5,Concentrated
90930,0,-10,,,-5,Concentrated
90971,0,4,,,2,Powerful
90976,0,4,,,2,Critical
90979,0,-3,,,-1,Quick
90982,0,-10,,,-5,Concentrated
90983,0,10,,,2,Brutal
90991,0,6,,,3,Focused
91005,0,-3,,,-1,Quick
91008,0,-10,,,-5,Concentrated
91017,0,6,,,3,Focused
91084,0,-1000,,,-500,Hasty
91110,0,-3000,,,-1500,Hasty
91127,0,4,,,2,Powerful
91132,0,4,,,2,Critical
91139,0,10,,,2,Brutal
91147,0,6,,,3,Focused
91162,0,-6000,,,-3000,Hasty
91266,0,-3000,,,-1500,Hasty
91268,0,-10,,,-5,Concentrated
91317,0,-3,,,-1,Quick
91320,0,-10,,,-5,Concentrated
91346,0,-10,,,-5,Concentrated
91424,0,-10,,,-5,Concentrated
91432,0,4,,,2,Accrual
91433,0,6,,,3,Focused
91465,0,4,,,2,Powerful
91470,0,4,,,2,Critical
91473,0,-3,,,-1,Quick
91476,0,-10,,,-5,Concentrated
91477,0,10,,,2,Brutal
91485,0,6,,,3,Focused
91502,0,-10,,,-5,Concentrated
91526,0,-3000,,,-1500,Hasty
91554,0,-10,,,-5,Concentrated
91577,0,-3,,,-1,Quick
91580,0,-10,,,-5,Concentrated
91595,0,4,,,2,Powerful
91600,0,4,,,2,Critical
91607,0,10,,,2,Brutal
91615,0,6,,,3,Focused
91658,0,-10,,,-5,Concentrated
91684,0,-10,,,-5,Concentrated
91707,0,-3,,,-1,Quick
91710,0,-10,,,-5,Concentrated
91734,0,-3000,,,-1500,Hasty
91736,0,-10,,,-5,Concentrated
91751,0,4,,,2,Powerful
91760,0,-660,,,-330,Hasty
91763,0,10,,,2,Brutal
91771,0,6,,,3,Focused
91788,0,-10,,,-5,Concentrated
91804,0,4,,,2,Powerful
91809,0,4,,,2,Critical
91812,0,-3,,,-1,Quick
91815,0,-10,,,-5,Concentrated
91816,0,10,,,2,Brutal
91824,0,6,,,3,Focused
91838,0,-3,,,-1,Quick
91841,0,-10,,,-5,Concentrated
91908,0,4,,,2,Powerful
91913,0,4,,,2,Critical
91917,0,-660,,,-330,Hasty
91920,0,10,,,2,Brutal
91928,0,6,,,3,Focused
91960,0,4,,,2,Powerful
91965,0,4,,,2,Critical
91972,0,10,,,2,Brutal
91980,0,6,,,3,Focused
92012,0,4,,,2,Powerful
92021,0,4,,,2,Critical
92024,0,10,,,2,Brutal
92032,0,6,,,3,Focused
92043,0,4,,,2,Critical
92049,0,-10,,,-5,Concentrated
92050,0,10,,,2,Brutal
92058,0,6,,,3,Focused
92073,0,-800,,,-400,Hasty
92090,0,4,,,2,Powerful
92095,0,4,,,2,Critical
92102,0,10,,,2,Brutal
92110,0,6,,,3,Focused
92125,0,-12000,,,-6000,Hasty
92127,0,-10,,,-5,Concentrated
92162,0,6,,,3,Focused
92205,0,-10,,,-5,Concentrated
92231,0,-10,,,-5,Concentrated
92246,0,4,,,2,Powerful
92251,0,4,,,2,Critical
92255,0,-660,,,-330,Hasty
92257,0,62,,8.0,31,Extra hit
92258,0,10,,,2,Brutal
92266,0,6,,,3,Focused
92306,0,-3,,,-1,Quick
92309,0,-10,,,-5,Concentrated
92318,0,6,,,3,Focused
92335,0,-10,,,-5,Concentrated
92361,0,-10,,,-5,Concentrated
92411,0,-660,,,-330,Hasty
92413,0,-10,,,-5,Concentrated
92414,0,10,,,2,Brutal
92422,0,6,,,3,Focused
92428,0,4,,,2,Powerful
92433,0,4,,,2,Critical
92437,0,-660,,,-330,Hasty
92439,0,-10,,,-5,Concentrated
92440,0,10,,,2,Brutal
92447,0,4,,,2,Accrual
92448,0,6,,,3,Focused
92454,0,4,,,2,Powerful
92459,0,4,,,2,Critical
92463,0,-660,,,-330,Hasty
92465,0,-10,,,-5,Concentrated
92466,0,10,,,2,Brutal
92474,0,6,,,3,Focused
92532,0,4,,,2,Powerful
92537,0,4,,,2,Critical
92540,0,-3,,,-1,Quick
92541,0,-800,,,-400,Hasty
92543,0,-10,,,-5,Concentrated
92544,0,10,,,2,Brutal
92552,0,6,,,3,Focused
92569,0,-10,,,-5,Concentrated
92584,0,12,4,1.1,20,Venom Belch (Epic)
92592,0,-3,,,-1,Quick
92595,0,-10,,,-5,Concentrated
92671,0,-2000,,,-1000,Hasty
92803,0,-10,,,-5,Concentrated
92827,0,-3000,,,-1500,Hasty
92829,0,-10,,,-5,Concentrated
92896,0,4,,,2,Powerful
92901,0,4,,,2,Critical
92908,0,10,,,2,Brutal
92916,0,6,,,3,Focused
92922,0,4,,,2,Powerful
92927,0,4,,,2,Critical
92933,0,-10,,,-5,Concentrated
92934,0,10,,,2,Brutal
92941,0,4,,,2,Accrual
92942,0,6,,,3,Focused
92956,0,-3,,,-1,Quick
92959,0,-10,,,-5,Concentrated
92968,0,6,,,3,Focused
92985,0,-10,,,-5,Concentrated
93009,0,-1000,,,-500,Hasty
93061,0,-3,,,-1,Quick
93064,0,-10,,,-5,Concentrated
93090,0,-10,,,-5,Concentrated
93140,0,-12000,,,-6000,Hasty
93142,0,-10,,,-5,Concentrated
93165,0,-3,,,-1,Quick
93168,0,-10,,,-5,Concentrated
93214,0,4,,,2,Critical
93218,0,-2000,,,-1000,Hasty
93220,0,-10,,,-5,Concentrated
93221,0,10,,,2,Brutal
93229,0,6,,,3,Focused
93244,0,-12000,,,-6000,Hasty
93261,0,4,,,2,Powerful
93266,0,4,,,2,Critical
93269,0,-3,,,-1,Quick
93272,0,-10,,,-5,Concentrated
93273,0,10,,,2,Brutal
93280,0,4,,,2,Accrual
93281,0,6,,,3,Focused
93426,0,-3000,,,-1500,Hasty
93428,0,-10,,,-5,Concentrated
93478,0,-18000,,,-9000,Hasty
93516,0,6,,,3,Focused
93531,0,-4500,,,-2250,Hasty
93557,0,-18000,,,-9000,Hasty
93559,0,-10,,,-5,Concentrated
93635,0,-3,,,-1,Quick
93638,0,-10,,,-5,Concentrated
93767,0,-3000,,,-1500,Hasty
93769,0,-10,,,-5,Concentrated
93770,0,4,,,2,Powerful
93772,0,4,,,2,Critical
93774,0,-3,,,-1,Quick
93775,0,-10,,,-5,Concentrated
93776,0,10,,,2,Brutal
93779,0,6,,,3,Focused
93795,0,-10,,,-5,Concentrated
93819,0,-10,,,-5,Hasty
93821,0,-10,,,-5,Concentrated
93888,0,4,,,3,Powerful
93893,0,4,,,2,Critical
93897,0,-2000,,,-1000,Hasty
93900,0,10,,,2,Brutal
93908,0,6,,,3,Focused
93926,0,195,,,150,Colossus Smash
93951,0,-10,,,-5,Concentrated
93966,0,4,,,2,Powerful
93971,0,4,,,2,Critical
93974,0,-3,,,-1,Quick
93975,0,-1000,,,-500,Hasty
93977,0,-10,,,-5,Concentrated
93978,0,10,,,2,Brutal
93985,0,4,,,2,Accrual
93986,0,6,,,3,Focused
93992,0,4,,,2,Powerful
93997,0,4,,,2,Critical
94000,0,-3,,,-1,Quick
94003,0,-10,,,-5,Concentrated
94004,0,10,,,2,Brutal
94012,0,6,,,3,Focused
94018,0,4,,,2,Powerful
94023,0,4,,,2,Critical
94029,0,-10,,,-5,Concentrated
94030,0,10,,,2,Brutal
94038,0,6,,,3,Focused
94064,0,22,7,1.1,37,Venom Belch (Epic)
94065,0,32,11,1.1,54,Venom Belch (Epic)
94066,0,42,14,1.1,71,Venom Belch (Epic)
94067,0,53,17,1.1,89,Venom Belch (Epic)
94068,0,63,21,1.1,106,Venom Belch (Epic)
94069,0,73,25,1.1,123,Venom Belch (Epic)
94070,0,83,28,1.1,140,Venom Belch (Epic)
94081,0,-10,,,-5,Concentrated
94107,0,-10,,,-5,Concentrated
94157,0,-18000,,,-9000,Hasty
94174,0,4,,,2,Powerful
94179,0,4,,,2,Critical
94187,0,10,,,2,Brutal
94195,0,6,,,3,Focused
94236,0,-660,,,-330,Hasty
94264,0,-10,,,-5,Concentrated
94288,0,-800,,,-400,Hasty
94290,0,-10,,,-5,Concentrated
94305,0,4,,,2,Powerful
94310,0,4,,,2,Critical
94314,0,-1200,,,-600,Hasty
94316,0,-10,,,-5,Concentrated
94317,0,10,,,2,Brutal
94325,0,6,,,3,Focused
94331,0,4,,,2,Powerful
94336,0,4,,,2,Critical
94340,0,-1000,,,-500,Hasty
94342,0,-10,,,-5,Concentrated
94343,0,10,,,2,Brutal
94350,0,4,,,2,Accrual
94351,0,6,,,3,Focused
94366,0,-800,,,-400,Hasty
94392,0,-6000,,,-3000,Hasty
94417,0,-3,,,-1,Quick
94418,0,-180000,,,-90000,Hasty
94420,0,-10,,,-5,Concentrated
94444,0,-9000,,,-4500,Hasty
94446,0,-10,,,-5,Concentrated
94455,0,6,,,3,Focused
94498,0,-10,,,-5,Concentrated
94524,0,-10,,,-5,Concentrated
94573,0,-3,,,-1,Quick
94576,0,-10,,,-5,Concentrated
94585,0,6,,,3,Focused
94600,0,-800,,,-400,Hasty
94602,0,-10,,,-5,Concentrated
94862,0,-10,,,-5,Concentrated
94886,0,-800,,,-400,Hasty
94888,0,-10,,,-5,Concentrated
94896,0,4,,,2,Accrual
94897,0,6,,,3,Focused
94981,0,4,,,2,Powerful
94993,0,10,,,2,Brutal
95001,0,6,,,3,Focused
95018,0,-10,,,-5,Concentrated
95042,0,-10000,,,-5000,Hasty
95059,0,4,,,2,Powerful
95064,0,4,,,2,Critical
95071,0,10,,,2,Brutal
95079,0,6,,,3,Focused
95120,0,-1000,,,-500,Hasty
95122,0,-10,,,-5,Concentrated
95146,0,-400,,,-200,Hasty
95148,0,-10,,,-5,Concentrated
95171,0,-3,,,-1,Quick
95172,0,-60000,,,-30000,Hasty
95174,0,-10,,,-5,Concentrated
95198,0,-800,,,-400,Hasty
95200,0,-10,,,-5,Concentrated
95226,0,-10,,,-5,Concentrated
95276,0,-180000,,,-90000,Hasty
95304,0,-10,,,-5,Concentrated
95330,0,-10,,,-5,Concentrated
95345,0,4,,,2,Powerful
95350,0,4,,,2,Critical
95357,0,10,,,2,Brutal
95365,0,6,,,3,Focused
95376,0,4,,,2,Critical
95383,0,10,,,2,Brutal
95391,0,6,,,3,Focused
95406,0,-4000,,,-2000,Hasty
95486,0,-10,,,-5,Concentrated
95527,0,4,,,2,Powerful
95532,0,4,,,2,Critical
95536,0,-400,,,-200,Hasty
95539,0,10,,,2,Brutal
95547,0,6,,,3,Focused
95562,0,-1000,,,-500,Hasty
95579,0,4,,,2,Powerful
95584,0,4,,,2,Critical
95588,0,-660,,,-330,Hasty
95591,0,10,,,2,Brutal
95599,0,6,,,3,Focused
95605,0,4,,,2,Powerful
95610,0,4,,,2,Critical
95614,0,-660,,,-330,Hasty
95616,0,-10,,,-5,Concentrated
95617,0,10,,,2,Brutal
95625,0,6,,,3,Focused
95668,0,-10,,,-5,Concentrated
95746,0,-10,,,-5,Concentrated
95772,0,-10,,,-5,Concentrated
95798,0,-10,,,-5,Concentrated
95824,0,-10,,,-5,Concentrated
95839,0,4,,,2,Powerful
95844,0,4,,,2,Critical
95851,0,10,,,2,Brutal
95859,0,6,,,3,Focused
95865,0,4,,,2,Powerful
95870,0,4,,,2,Critical
95874,0,-1000,,,-500,Hasty
95876,0,-10,,,-5,Concentrated
95877,0,10,,,2,Brutal
95885,0,6,,,3,Focused
95929,0,-3,,,-1,Quick
95932,0,-10,,,-5,Concentrated
95940,0,4,,,2,Accrual
95941,0,6,,,3,Focused
95958,0,-10,,,-5,Concentrated
95984,0,-10,,,-5,Concentrated
96019,0,6,,,3,Focused
96036,0,-10,,,-5,Concentrated
96086,0,-18000,,,-9000,Hasty
96104,0,4,,,2,Powerful
96109,0,4,,,2,Critical
96112,0,-3,,,-1,Quick
96115,0,-10,,,-5,Concentrated
96116,0,10,,,2,Brutal
96124,0,6,,,3,Focused
96167,0,-10,,,-5,Concentrated
96190,0,-3,,,-1,Quick
96193,0,-10,,,-5,Concentrated
96201,0,4,,,2,Accrual
96202,0,6,,,3,Focused
96216,0,-3,,,-1,Quick
96219,0,-10,,,-5,Concentrated
96234,0,4,,,3,Powerful
96239,0,4,,,2,Critical
96245,0,-10,,,-5,Concentrated
96246,0,10,,,2,Brutal
96254,0,6,,,3,Focused
96260,0,4,,,2,Powerful
96265,0,4,,,2,Critical
96268,0,-3,,,-1,Quick
96271,0,-10,,,-5,Concentrated
96272,0,10,,,2,Brutal
96280,0,6,,,3,Focused
96286,0,4,,,2,Powerful
96291,0,4,,,2,Critical
96297,0,-10,,,-5,Concentrated
96298,0,10,,,2,Brutal
96306,0,6,,,3,Focused
96323,0,-10,,,-5,Concentrated
96373,0,-6000,,,-3000,Hasty
96425,0,-400,,,-200,Hasty
96427,0,-10,,,-5,Concentrated
96468,0,4,,,3,Powerful
96473,0,4,,,2,Critical
96479,0,-10,,,-5,Concentrated
96480,0,10,,,2,Brutal
96488,0,6,,,3,Focused
96503,0,-18000,,,-9000,Hasty
96505,0,-10,,,-5,Concentrated
96529,0,-800,,,-400,Hasty
96591,0,4,,,2,Accrual
96592,0,6,,,3,Focused
96598,0,4,,,2,Powerful
96603,0,4,,,2,Critical
96610,0,10,,,2,Brutal
96618,0,6,,,3,Focused
96633,0,-9000,,,-4500,Hasty
96685,0,-9000,,,-4500,Hasty
96711,0,-18000,,,-9000,Hasty
96713,0,-10,,,-5,Concentrated
96754,0,4,,,2,Powerful
96759,0,4,,,2,Critical
96763,0,-4000,,,-2000,Hasty
96765,0,-10,,,-5,Concentrated
96766,0,10,,,2,Brutal
96774,0,6,,,3,Focused
96944,0,-3,,,-1,Quick
96947,0,-10,,,-5,Concentrated
96962,0,4,,,2,Powerful
96967,0,4,,,2,Critical
96971,0,-1200,,,-600,Hasty
96973,0,-10,,,-5,Concentrated
96974,0,10,,,2,Brutal
96982,0,6,,,3,Focused
97022,0,-3,,,-1,Quick
97025,0,-10,,,-5,Concentrated
97034,0,6,,,3,Focused
97040,0,4,,,2,Powerful
97045,0,4,,,2,Critical
97052,0,10,,,2,Brutal
97060,0,6,,,3,Focused
97101,0,-1000,,,-500,Hasty
97103,0,-10,,,-5,Concentrated
97181,0,-10,,,-5,Concentrated
97248,0,4,,,2,Powerful
97253,0,4,,,2,Critical
97260,0,10,,,2,Brutal
97267,0,4,,,2,Accrual
97268,0,6,,,3,Focused
97285,0,-10,,,-5,Concentrated
97294,0,6,,,3,Focused
97308,0,-3,,,-1,Quick
97311,0,-10,,,-5,Concentrated
97335,0,-18000,,,-9000,Hasty
97337,0,-10,,,-5,Concentrated
97352,0,4,,,2,Powerful
97357,0,4,,,2,Critical
97364,0,10,,,2,Brutal
97372,0,6,,,3,Focused
97378,0,4,,,2,Powerful
97383,0,4,,,2,Critical
97390,0,10,,,2,Brutal
97398,0,6,,,3,Focused
97415,0,-10,,,-5,Concentrated
97441,0,-10,,,-5,Concentrated
97465,0,-1000,,,-500,Hasty
97467,0,-10,,,-5,Concentrated
97508,0,4,,,2,Powerful
97520,0,10,,,2,Brutal
97528,0,6,,,3,Focused
97543,0,-20000,,,-10000,Hasty
97587,0,4,,,2,Powerful
97592,0,4,,,2,Critical
97598,0,-10,,,-5,Concentrated
97607,0,6,,,3,Focused
97700,0,-660,,,-330,Hasty
97702,0,-10,,,-5,Concentrated
97711,0,6,,,3,Focused
97725,0,-3,,,-1,Quick
97728,0,-10,,,-5,Concentrated
97736,0,4,,,2,Accrual
97737,0,6,,,3,Focused
97769,0,4,,,2,Powerful
97774,0,4,,,2,Critical
97780,0,-10,,,-5,Concentrated
97781,0,10,,,2,Brutal
97789,0,6,,,3,Focused
97832,0,-10,,,-5,Concentrated
97978,0,4,,,2,Powerful
97983,0,4,,,2,Critical
97987,0,-300,,,-150,Hasty
97989,0,-10,,,-5,Concentrated
97990,0,10,,,2,Brutal
97998,0,6,,,3,Focused
98015,0,-10,,,-5,Concentrated
98023,0,4,,,2,Accrual
98024,0,6,,,3,Focused
98065,0,-3000,,,-1500,Hasty
98067,0,-10,,,-5,Concentrated
98145,0,-10,,,-5,Concentrated
98273,0,-9000,,,-4500,Hasty
98290,0,4,,,2,Powerful
98295,0,4,,,2,Critical
98302,0,10,,,2,Brutal
98310,0,6,,,3,Focused
98524,0,4,,,2,Powerful
98529,0,4,,,2,Critical
98532,0,-3,,,-1,Quick
98533,0,-800,,,-400,Hasty
98535,0,-10,,,-5,Concentrated
98536,0,10,,,2,Brutal
98544,0,6,,,3,Focused
98611,0,-660,,,-330,Hasty
98613,0,-10,,,-5,Concentrated
98622,0,6,,,3,Focused
98784,0,4,,,2,Powerful
98789,0,4,,,2,Critical
98795,0,-10,,,-5,Concentrated
98796,0,10,,,2,Brutal
98804,0,6,,,3,Focused
99107,0,-10,,,-5,Concentrated
99122,0,4,,,2,Powerful
99127,0,4,,,2,Critical
99130,0,-3,,,-1,Quick
99131,0,-1200,,,-600,Hasty
99133,0,-10,,,-5,Concentrated
99134,0,10,,,2,Brutal
99142,0,6,,,3,Focused
99235,0,-12000,,,-6000,Hasty
99261,0,-6000,,,-3000,Hasty
99341,0,-10,,,-5,Concentrated
99434,0,4,,,2,Powerful
99439,0,4,,,2,Critical
99443,0,-1000,,,-500,Hasty
99445,0,-10,,,-5,Concentrated
99446,0,10,,,2,Brutal
99456,0,6,,,3,Focused
99473,0,-10,,,-5,Concentrated
99497,0,-1000,,,-500,Hasty
99499,0,-10,,,-5,Concentrated
99551,0,-10,,,-5,Concentrated
99566,0,4,,,2,Powerful
99571,0,4,,,2,Critical
99575,0,-660,,,-330,Hasty
99577,0,-10,,,-5,Concentrated
99578,0,10,,,2,Brutal
99586,0,6,,,3,Focused
99675,0,4,,,2,Critical
99690,0,6,,,3,Focused
99785,0,-10,,,-5,Concentrated
99802,0,-10,,,-5,Concentrated
99803,0,4,,,2,Powerful
99917,0,-10,,,-5,Concentrated
99932,0,4,,,2,Powerful
99937,0,4,,,2,Critical
99941,0,-4000,,,-2000,Hasty
99944,0,10,,,2,Brutal
99952,0,6,,,3,Focused
99967,0,-10,,,-5,Hasty
99984,0,4,,,2,Powerful
99989,0,4,,,2,Critical
99993,0,-600,,,-500,Hasty
99995,0,-10,,,-5,Concentrated
99996,0,10,,,2,Brutal
100253,0,4,,,2,Powerful
100258,0,4,,,2,Critical
100262,0,-6000,,,-3000,Hasty
100265,0,10,,,2,Brutal
100273,0,6,,,3,Focused
102214,0,25,,,75,Beacon
118156,0,15,,,10,Talent
118252,1,15,,,10,Weak pieces
118279,0,15,,,5,Talent
118463,1,50,,,20,Weak pieces
118574,0,42,26,5.0,21,Extra hit
118601,0,40,,,20,Weak pieces
118645,0,15,,,5,Talent
118645,1,7,,,5,Talent
118852,0,15,,,5,Talent
270767,0,18,,2.45,26,Round four
270768,0,3,,0.7,4,Round four
271781,1,91,,,70,Titanic Mutilate
271782,1,91,,,70,Titanic Mutilate
271785,1,91,,,70,Titanic Mutilate
271786,1,91,,,70,Titanic Mutilate
271787,1,91,,,70,Titanic Mutilate
271788,1,91,,,70,Titanic Mutilate
271789,1,91,,,70,Titanic Mutilate
271790,1,91,,,70,Titanic Mutilate
271791,1,91,,,70,Titanic Mutilate
271792,1,91,,,70,Titanic Mutilate
271793,1,91,,,70,Titanic Mutilate
271794,1,91,,,70,Titanic Mutilate
271795,1,91,,,70,Titanic Mutilate
271796,1,91,,,70,Titanic Mutilate
272624,1,26,,1.105,51,Molten Earth
272806,0,774,186,27.0,258,Extra hit
273057,0,,,0.72,,Round four
273058,0,6,,1.32,10,Round four
273561,0,165,,,100,Ice Lash
274174,0,348,32,24,174,Extra hit
274357,0,59,11,0.353,84,Devil's Ignition
274370,0,2,,0.78,1,Extra hit
274397,0,156,27,0.588,223,Devil's Ignition
274398,0,198,32,0.706,283,Devil's Ignition
274399,0,214,39,1.529,305,Devil's Ignition
274400,0,251,42,1.646,359,Devil's Ignition
274401,0,274,46,1.764,392,Devil's Ignition
274402,0,329,56,2.352,470,Devil's Ignition
274403,0,76,14,0.353,109,Devil's Ignition
274404,0,100,18,0.353,143,Devil's Ignition
274405,0,102,22,0.47,145,Devil's Ignition
274590,1,10,,,25,Arcane Gunslinger
274732,0,15,5,0.504,10,Energy Bolt
274743,0,32,6,0.63,21,Energy Bolt
274744,0,54,11,1.008,36,Energy Bolt
274745,0,99,17,1.512,66,Energy Bolt
274746,0,150,23,2.268,100,Energy Bolt
274747,0,207,27,2.268,138,Energy Bolt
274748,0,273,35,2.52,182,Energy Bolt
274749,0,339,42,2.772,226,Energy Bolt
274750,0,417,51,2.898,278,Energy Bolt
274751,0,503,60,3.024,335,Energy Bolt
274752,0,594,86,3.276,396,Energy Bolt
274753,0,675,98,3.528,450,Energy Bolt
274754,0,714,102,3.78,476,Energy Bolt
274755,0,858,122,5.04,572,Energy Bolt
274977,0,139,,1.382,87,Astral Flare
274991,0,218,,1.843,136,Astral Flare
274992,0,314,,2.304,196,Astral Flare
274993,0,427,,2.65,267,Astral Flare
274994,0,558,,3.11,349,Astral Flare
274995,0,709,,3.456,443,Astral Flare
274996,0,798,,3.571,499,Astral Flare
274997,0,942,,3.917,589,Astral Flare
274998,0,954,,4.608,596,Astral Flare
274999,0,1139,,5.76,712,Astral Flare
275320,2,120,,,75,Compound Shot
275330,2,120,,,75,Compound Shot
275331,2,120,,,75,Compound Shot
275332,2,120,,,75,Compound Shot
275333,2,120,,,75,Compound Shot
275334,2,120,,,75,Compound Shot
275335,2,120,,,75,Compound Shot
275448,0,23,,0.382,21,Divine Missiles
275449,0,47,,0.51,31,Divine Missiles
275450,0,72,,0.637,48,Divine Missiles
275451,0,147,,0.892,98,Divine Missiles
275452,0,107,,0.765,71,Divine Missiles
275453,0,192,,1.02,128,Divine Missiles
275454,0,233,,1.147,155,Divine Missiles
275455,0,267,,1.274,178,Divine Missiles
275456,0,306,,1.402,204,Divine Missiles
275457,0,332,,1.529,221,Divine Missiles
275458,0,357,,1.657,238,Divine Missiles
275459,0,408,,1.912,272,Divine Missiles
275460,0,459,,2.166,306,Divine Missiles
275655,1,128,,,80,Serpent Strike
275663,1,128,,,80,Serpent Strike
275664,1,128,,,80,Serpent Strike
275665,1,128,,,80,Serpent Strike
275666,1,128,,,80,Serpent Strike
275667,1,128,,,80,Serpent Strike
275668,1,128,,,80,Serpent Strike
275669,1,128,,,80,Serpent Strike
275675,1,128,,,80,Serpent Strike
275761,0,,,1.5,,Round four
275817,0,35,,0.382,23,Shadow Missiles
275819,0,47,,0.509,31,Shadow Missiles
275820,0,72,,0.636,48,Shadow Missiles
275821,0,147,,0.89,98,Shadow Missiles
275822,0,107,,0.763,71,Shadow Missiles
275823,0,192,,1.018,128,Shadow Missiles
275824,0,233,,1.145,155,Shadow Missiles
275825,0,267,,1.272,178,Shadow Missiles
275826,0,306,,1.399,204,Shadow Missiles
275827,0,330,,1.526,220,Shadow Missiles
275828,0,356,,1.654,237,Shadow Missiles
275829,0,407,,1.908,271,Shadow Missiles
275830,0,458,,2.162,305,Shadow Missiles
276116,0,375,,,150,Upheaval
276743,0,138,47,1.976,106,Arctis
276743,1,13,,,10,Arctis
276763,0,187,60,2.288,144,Arctis
276763,1,18,,,14,Arctis
276764,0,265,77,2.704,204,Arctis
276764,1,25,,,19,Arctis
276765,0,342,95,3.12,263,Arctis
276765,1,33,,,25,Arctis
276766,0,424,113,3.536,326,Arctis
276766,1,40,,,31,Arctis
276767,0,523,135,3.952,402,Arctis
276767,1,49,,,38,Arctis
276768,0,624,157,4.368,480,Arctis
276768,1,60,,,46,Arctis
276769,0,736,199,4.784,566,Arctis
276769,1,70,,,54,Arctis
276770,0,880,238,5.2,677,Arctis
276770,1,81,,,62,Arctis
276771,0,976,264,5.616,751,Arctis
276771,1,92,,,71,Arctis
276772,0,1054,285,6.032,811,Arctis
276772,1,100,,,77,Arctis
276773,0,1238,334,7.072,952,Arctis
276773,1,117,,,90,Arctis
276811,0,20,,,6,Shadow Shot
276811,2,162,,,50,Shadow Shot
276828,0,32,,,10,Shadow Shot
276828,2,162,,,50,Shadow Shot
276829,0,46,,,14,Shadow Shot
276829,2,179,,,55,Shadow Shot
276830,0,65,,,20,Shadow Shot
276830,2,195,,,60,Shadow Shot
276831,0,95,,,29,Shadow Shot
276831,2,195,,,60,Shadow Shot
276832,0,228,,,70,Shadow Shot
276832,2,212,,,65,Shadow Shot
276833,0,420,,,129,Shadow Shot
276833,2,228,,,70,Shadow Shot
276834,0,533,,,164,Shadow Shot
276834,2,228,,,70,Shadow Shot
276995,0,48,4,0.448,34,Shadow Mend
276997,0,80,8,0.717,57,Shadow Mend
276998,0,123,11,1.075,88,Shadow Mend
276999,0,178,15,1.523,127,Shadow Mend
277000,0,245,21,2.061,175,Shadow Mend
277001,0,335,28,2.688,239,Shadow Mend
277002,0,455,36,3.405,325,Shadow Mend
277181,0,40,,0.875,115,Round four
277551,1,112,,,70,Loa's Assault
277552,1,112,,,70,Loa's Assault
277878,0,30,,,100,Arcane Crusade
277880,0,-25,,,-44,Arcane Crusade
277880,1,-25,,,-44,Arcane Crusade
277883,2,-33,,,-80,Arcane Crusade
277884,2,30,,,150,Arcane Crusade
277900,0,422,,3.6,281,Entropy
277913,0,540,,4.2,360,Entropy
277914,0,812,,5.1,541,Entropy
277915,0,894,,5.7,596,Entropy
278018,1,13,,,30,Big Flaming Grimfire
278018,2,13,,,30,Big Flaming Grimfire
278061,0,240,,,150,Zandalari Glaive
278062,0,240,,,150,Zandalari Glaive
278242,0,240,,,150,Zandalari Glaive
278243,0,240,,,150,Zandalari Glaive
278244,0,240,,,150,Zandalari Glaive
278245,0,240,,,150,Zandalari Glaive
278246,0,240,,,150,Zandalari Glaive
278247,0,240,,,150,Zandalari Glaive
278254,0,240,,,150,Zandalari Glaive
278255,0,240,,,150,Zandalari Glaive
278256,0,240,,,150,Zandalari Glaive
278257,0,240,,,150,Zandalari Glaive
278258,0,240,,,150,Zandalari Glaive
278259,0,240,,,150,Zandalari Glaive
278344,0,-2500,,,-4000,Round four
278348,0,-3000,,,-5000,Round four
278745,0,48,,,120,Templar's Slash
278748,0,52,,,130,Templar's Slash
278749,0,60,,,150,Templar's Slash
278750,0,80,,,200,Templar's Slash
278751,0,90,,,225,Templar's Slash
278752,0,120,,,300,Templar's Slash
278753,0,120,,,300,Templar's Slash
280230,1,39,3,,26,Sever
280231,1,54,3,,36,Sever
280232,1,69,3,,46,Sever
280233,1,90,3,,60,Sever
280234,1,114,3,,76,Sever
280425,0,85,,2.352,61,Gravity Bomb
280426,0,118,,2.893,84,Gravity Bomb
280427,0,155,,3.64,111,Gravity Bomb
280428,0,202,,4.62,144,Gravity Bomb
280429,0,244,,5.227,174,Gravity Bomb
280430,0,290,,5.833,207,Gravity Bomb
280970,0,32,5,3.0,21,Gaze of C'Thun
280970,1,32,5,2.1,21,Gaze of C'Thun
280971,0,57,6,3.45,38,Gaze of C'Thun
280971,1,57,6,2.415,38,Gaze of C'Thun
280972,0,81,8,4.2521,54,Gaze of C'Thun
280972,1,81,8,2.9764,54,Gaze of C'Thun
280973,0,123,11,3.4588,82,Gaze of C'Thun
280973,1,123,11,2.4212,82,Gaze of C'Thun
280974,0,165,14,4.1538,110,Gaze of C'Thun
280974,1,165,14,2.9077,110,Gaze of C'Thun
280975,0,212,18,4.4758,141,Gaze of C'Thun
280975,1,212,18,3.133,141,Gaze of C'Thun
280976,0,272,23,5.1173,181,Gaze of C'Thun
280976,1,272,23,3.5821,181,Gaze of C'Thun
280977,0,354,29,5.7588,236,Gaze of C'Thun
280977,1,354,29,4.0312,236,Gaze of C'Thun
280978,0,530,35,5.3336,353,Gaze of C'Thun
280978,1,530,35,3.7335,353,Gaze of C'Thun
280979,0,612,42,5.8682,408,Gaze of C'Thun
280979,1,612,42,4.1078,408,Gaze of C'Thun
281324,1,-15,,,-10,Round four
281809,0,18,,0.057,36,Hailstorm
281810,0,32,,0.115,63,Hailstorm
281811,0,47,,0.115,92,Hailstorm
281812,0,65,,0.173,128,Hailstorm
281813,0,85,,0.173,166,Hailstorm
281814,0,108,,0.23,212,Hailstorm
281815,0,139,,0.23,273,Hailstorm
281816,0,178,,0.288,350,Hailstorm
281817,0,217,,0.345,426,Hailstorm
281847,0,19,,0.1,31,Fire Storm
281848,0,43,,0.133,69,Fire Storm
281849,0,69,,0.167,111,Fire Storm
281850,0,100,,0.2,161,Fire Storm
281851,0,110,,0.267,177,Fire Storm
281852,0,168,,0.533,270,Fire Storm
281853,0,210,,0.667,338,Fire Storm
283006,0,,,1.4,,Venom Belch
283344,0,104,,,65,Deconstruct
283764,0,81,,,65,Breakers
283764,2,4,,,3,Breakers
283856,0,81,,,65,Breakers
283856,2,39,,,31,Breakers
283857,0,81,,,65,Breakers
283857,2,5,,,4,Breakers
283858,0,81,,,65,Breakers
283858,2,6,,,5,Breakers
283859,0,81,,,65,Breakers
283859,2,9,,,7,Breakers
283860,0,81,,,65,Breakers
283860,2,10,,,8,Breakers
283861,0,81,,,65,Breakers
283861,2,16,,,13,Breakers
283862,0,81,,,65,Breakers
283862,2,23,,,18,Breakers
283863,0,81,,,65,Breakers
283863,2,34,,,27,Breakers
283864,0,104,,,65,Deconstruct
283865,0,104,,,65,Deconstruct
283866,0,104,,,65,Deconstruct
283867,0,104,,,65,Deconstruct
283868,0,104,,,65,Deconstruct
283869,0,104,,,65,Deconstruct
283870,0,104,,,65,Deconstruct
283871,0,104,,,65,Deconstruct
283922,1,10,,,20,Shadowseer
284079,1,98,,,75,Focused Burst
284084,1,98,,,75,Focused Burst
284217,0,10,,,100,Starburst ramp
284313,0,10,,,20,Round four
284313,1,10,,,20,Round four
284313,2,10,,,20,Round four
284517,2,342,,,263,Big Game Shot
284520,0,13,,,10,Big Game Shot
284520,2,358,,,275,Big Game Shot
284521,0,26,,,20,Big Game Shot
284521,2,374,,,288,Big Game Shot
284522,0,39,,,30,Big Game Shot
284522,2,390,,,300,Big Game Shot
284523,0,52,,,40,Big Game Shot
284523,2,422,,,325,Big Game Shot
284524,0,78,,,60,Big Game Shot
284524,2,504,,,388,Big Game Shot
284525,0,104,,,80,Big Game Shot
284525,2,569,,,438,Big Game Shot
284526,0,143,,,110,Big Game Shot
284526,2,650,,,500,Big Game Shot
284527,0,182,,,140,Big Game Shot
284527,2,715,,,550,Big Game Shot
284559,0,44,15,3.48,30,Razorlash
284689,0,,,1.0625,,Round four
284689,1,,,0.53125,,Round four
284908,0,18,,,14,Oil Dipped Arrow
284909,0,42,,,32,Oil Dipped Arrow
284910,0,65,,,50,Oil Dipped Arrow
284911,0,118,,,91,Oil Dipped Arrow
284912,0,165,,,127,Oil Dipped Arrow
284913,0,228,,,175,Oil Dipped Arrow
284914,0,287,,,221,Oil Dipped Arrow
284915,0,364,,,280,Oil Dipped Arrow
284916,0,497,,,382,Oil Dipped Arrow
284917,0,731,,,562,Oil Dipped Arrow
284918,0,894,,,688,Oil Dipped Arrow
284920,0,16,,,12,Bone Toss
285228,0,9,,0.234,5,Potion Toss
285228,2,45,13,1.44,25,Potion Toss
285309,0,150,,3.375,100,Cleric's Light
285446,0,17,5,0.25,66,Hammerstorm
285450,0,19,6,0.25,74,Hammerstorm
285451,0,22,7,0.25,84,Hammerstorm
285452,0,24,7,0.25,94,Hammerstorm
285647,0,45,,,75,Mechanical Arm
285647,1,17,3,2.07,29,Mechanical Arm
285652,0,45,,,75,Mechanical Arm
285652,1,34,3,0.63,56,Mechanical Arm
285653,0,45,,,75,Mechanical Arm
285653,1,62,5,0.9,104,Mechanical Arm
285654,0,45,,,75,Mechanical Arm
285654,1,124,9,1.26,206,Mechanical Arm
285655,0,45,,,75,Mechanical Arm
285655,1,233,16,1.8,389,Mechanical Arm
285656,0,45,,,75,Mechanical Arm
285656,1,372,23,2.34,620,Mechanical Arm
285657,0,45,,,75,Mechanical Arm
285657,1,535,30,2.79,891,Mechanical Arm
285658,0,45,,,75,Mechanical Arm
285658,1,682,36,3.24,1136,Mechanical Arm
285659,0,45,,,75,Mechanical Arm
285659,1,748,41,3.6,1247,Mechanical Arm
285660,0,45,,,75,Mechanical Arm
285660,1,878,49,4.5,1464,Mechanical Arm
285916,0,153,,,203,Knifestorm
285922,0,218,,0.213,290,Knifestorm
285923,0,290,,0.32,386,Knifestorm
285924,0,445,,0.427,592,Knifestorm
285925,0,695,,0.533,925,Knifestorm
286054,0,75,25,3.48,52,Razorlash
286055,0,109,36,3.48,75,Razorlash
286056,0,141,46,3.48,97,Razorlash
286057,0,174,58,3.48,120,Razorlash
286058,0,206,68,3.48,142,Razorlash
286059,0,239,80,3.48,165,Razorlash
286060,0,271,90,3.48,187,Razorlash
286153,0,15,5,1.4,25,Venom Belch
286154,0,28,9,1.4,47,Venom Belch
286155,0,42,14,1.4,70,Venom Belch
286156,0,55,18,1.4,92,Venom Belch
286157,0,69,23,1.4,115,Venom Belch
286158,0,82,27,1.4,137,Venom Belch
286159,0,96,32,1.4,160,Venom Belch
286207,0,60,,0.133,112,Localized Storm
286208,0,86,,0.133,160,Localized Storm
286209,0,115,,0.2,213,Localized Storm
286210,0,184,,0.267,341,Localized Storm
286213,0,275,,0.333,509,Localized Storm
286298,0,142,,,98,Shadow Smash
286356,0,62,15,1.125,50,Scorched Earth
286357,0,91,20,1.375,73,Scorched Earth
286358,0,119,24,1.625,95,Scorched Earth
286359,0,158,31,1.875,126,Scorched Earth
286360,0,191,36,2.125,153,Scorched Earth
286361,0,238,48,2.375,190,Scorched Earth
286362,0,276,50,2.625,221,Scorched Earth
286363,0,319,58,2.875,255,Scorched Earth
286364,0,361,68,3.125,289,Scorched Earth
286365,0,381,70,3.25,305,Scorched Earth
286366,0,446,81,3.875,357,Scorched Earth
286372,0,35,9,0.875,28,Perilous Pain
286373,0,70,15,6.25,56,Perilous Pain
286374,0,104,22,5,83,Perilous Pain
286375,0,144,29,1.875,115,Perilous Pain
286376,0,188,36,2.125,150,Perilous Pain
286377,0,241,44,2.5,193,Perilous Pain
286378,0,288,52,3,230,Perilous Pain
286379,0,320,60,3.5,256,Perilous Pain
286380,0,350,65,5.125,280,Perilous Pain
286381,0,406,74,6,325,Perilous Pain
286395,0,142,,,98,Shadow Smash
286396,0,142,,,98,Shadow Smash
286397,0,142,,,98,Shadow Smash
286398,0,142,,,98,Shadow Smash
286399,0,142,,,98,Shadow Smash
286422,0,23,,,18,Bone Toss
286423,0,42,,,32,Bone Toss
286424,0,69,,,53,Bone Toss
286425,0,105,,,81,Bone Toss
286426,0,137,,,105,Bone Toss
286427,0,255,,,196,Bone Toss
286450,0,13,,0.27,7,Potion Toss
286450,2,68,23,1.62,38,Potion Toss
286451,0,23,,0.297,13,Potion Toss
286451,2,126,36,1.8,70,Potion Toss
286452,0,32,,0.324,18,Potion Toss
286452,2,185,45,1.98,103,Potion Toss
286453,0,41,,0.36,23,Potion Toss
286453,2,238,58,2.16,132,Potion Toss
286454,0,47,,0.387,26,Potion Toss
286454,2,270,63,2.34,150,Potion Toss
286455,0,58,,0.45,32,Potion Toss
286455,2,335,72,2.7,186,Potion Toss
286456,0,63,,0.477,35,Potion Toss
286456,2,367,77,2.88,204,Potion Toss
286457,0,65,,0.477,36,Potion Toss
286457,2,387,83,2.88,215,Potion Toss
286458,0,68,,0.477,38,Potion Toss
286458,2,407,86,2.88,226,Potion Toss
286459,0,94,,0.54,52,Potion Toss
286459,2,556,95,3.24,309,Potion Toss
286460,0,101,,0.657,56,Potion Toss
286460,2,603,104,3.96,335,Potion Toss
286461,0,142,,0.9,79,Potion Toss
286461,2,851,126,5.4,473,Potion Toss
286462,0,162,,0.9,90,Potion Toss
286462,2,961,140,5.4,534,Potion Toss
287860,0,38,,,19,Devour Mind
287861,0,68,,,34,Devour Mind
287862,0,100,,,50,Devour Mind
287863,0,136,,,68,Devour Mind
287864,0,178,,,89,Devour Mind
287865,0,226,,,113,Devour Mind
287866,0,272,,,136,Devour Mind
287867,0,286,,,143,Devour Mind
287868,0,344,,,172,Devour Mind
288987,0,30,,,15,Round four
288987,1,50,,,25,Round four
289090,0,90,,,180,Fracture
289091,0,160,,,320,Fracture
289092,0,260,,,520,Fracture
289093,0,380,,,760,Fracture
289094,0,525,,,1050,Fracture
289095,0,700,,,1400,Fracture
289140,0,128,12,2,64,Rocket Launcher
289141,0,174,14,2.5,87,Rocket Launcher
289142,0,236,20,3,118,Rocket Launcher
289143,0,330,32,3.5,165,Rocket Launcher
289144,0,442,48,4,221,Rocket Launcher
289145,0,590,48,5,295,Rocket Launcher
289330,0,43,19,0.8267,27,Snapseed
289331,0,91,22,1.0133,57,Snapseed
289332,0,149,29,1.24,93,Snapseed
289333,0,218,40,1.5333,136,Snapseed
289334,0,302,54,1.88,189,Snapseed
289335,0,408,69,2.3067,255,Snapseed
289336,0,536,88,11.5738,335,Snapseed
299969,0,270,,12.0,90,Extra hit
299979,1,100,,,50,Weak pieces
301097,0,204,24,1.23,314,Verdant Convergence
301098,0,296,31,1.49,455,Verdant Convergence
301099,0,370,39,1.76,569,Verdant Convergence
301100,0,439,44,2.02,676,Verdant Convergence
301101,0,1442,171,6.12,2219,Verdant Convergence
301102,0,350,82,92.6,539,Verdant Convergence
301103,0,1930,231,6.99,2969,Verdant Convergence
301104,0,2330,280,8.74,3584,Verdant Convergence
417699,0,41,,,100,Lava Sweep
417699,1,20,,,50,Lava Sweep
417699,2,2,,0.15,5,Lava Sweep
417709,0,43,,,105,Lava Sweep
417709,1,20,,,50,Lava Sweep
417709,2,3,1,0.15,8,Lava Sweep
417710,0,45,,,110,Lava Sweep
417710,1,24,,,60,Lava Sweep
417710,2,4,1,0.15,11,Lava Sweep
417711,0,47,,,115,Lava Sweep
417711,1,28,,,70,Lava Sweep
417711,2,5,2,0.15,14,Lava Sweep
417712,0,49,,,120,Lava Sweep
417712,1,32,,,80,Lava Sweep
417712,2,6,2,0.15,17,Lava Sweep
417713,0,51,,,125,Lava Sweep
417713,1,36,,,90,Lava Sweep
417713,2,8,2,0.15,20,Lava Sweep
417714,0,55,,,135,Lava Sweep
417714,1,40,,,100,Lava Sweep
417714,2,9,3,0.15,24,Lava Sweep
417715,0,55,,,135,Lava Sweep
417715,1,40,,,100,Lava Sweep
417715,2,10,3,0.15,27,Lava Sweep
782510,2,4,,,2,Worldforged
782512,2,4,,,2,Worldforged
782514,2,4,,,2,Worldforged
782516,2,4,,,2,Worldforged
782518,2,4,,,2,Worldforged
782520,2,4,,,2,Worldforged
782524,2,4,,,2,Worldforged
782526,2,4,,,2,Worldforged
782530,2,4,,,2,Worldforged
782532,2,4,,,2,Worldforged
782534,2,4,,,2,Worldforged
782536,2,4,,,2,Worldforged
782538,2,4,,,2,Worldforged
782540,2,4,,,2,Worldforged
782542,2,4,,,2,Worldforged
782544,2,4,,,2,Worldforged
782546,2,4,,,2,Worldforged
782548,2,4,,,2,Worldforged
782550,2,4,,,2,Worldforged
782552,2,4,,,2,Worldforged
782554,2,4,,,2,Worldforged
782556,2,4,,,2,Worldforged
782560,2,4,,,2,Worldforged
782562,2,4,,,2,Worldforged
782564,2,4,,,2,Worldforged
782566,2,4,,,2,Worldforged
782568,2,4,,,2,Worldforged
782570,2,4,,,2,Worldforged
782572,2,4,,,2,Worldforged
782574,2,4,,,2,Worldforged
782576,2,4,,,2,Worldforged
782578,2,4,,,2,Worldforged
782580,2,4,,,2,Worldforged
782582,2,4,,,2,Worldforged
782584,2,4,,,2,Worldforged
782586,2,4,,,2,Worldforged
782588,2,4,,,2,Worldforged
782590,2,4,,,2,Worldforged
782594,2,4,,,2,Worldforged
782596,2,4,,,2,Worldforged
782598,2,4,,,2,Worldforged
782600,2,4,,,2,Worldforged
782602,2,4,,,2,Worldforged
782604,2,4,,,2,Worldforged
782606,2,4,,,2,Worldforged
782608,2,4,,,2,Worldforged
782610,2,4,,,2,Worldforged
782612,2,4,,,2,Worldforged
782614,2,4,,,2,Worldforged
782616,2,4,,,2,Worldforged
782618,2,4,,,2,Worldforged
782620,2,4,,,2,Worldforged
782622,2,4,,,2,Worldforged
782624,2,4,,,2,Worldforged
782626,2,4,,,2,Worldforged
782628,2,4,,,2,Worldforged
782630,2,4,,,2,Worldforged
782632,2,4,,,2,Worldforged
782634,2,4,,,2,Worldforged
782636,2,4,,,2,Worldforged
782638,2,4,,,2,Worldforged
782640,2,4,,,2,Worldforged
782642,2,4,,,2,Worldforged
782644,2,4,,,2,Worldforged
782646,2,4,,,2,Worldforged
782648,2,4,,,2,Worldforged
782650,2,4,,,2,Worldforged
782652,2,4,,,2,Worldforged
782654,2,4,,,2,Worldforged
782656,2,4,,,2,Worldforged
782658,2,4,,,2,Worldforged
782660,2,4,,,2,Worldforged
782662,2,4,,,2,Worldforged
782664,2,4,,,2,Worldforged
782666,2,4,,,2,Worldforged
782668,2,4,,,2,Worldforged
782670,2,4,,,2,Worldforged
782672,2,4,,,2,Worldforged
782674,2,4,,,2,Worldforged
782676,2,4,,,2,Worldforged
782678,2,4,,,2,Worldforged
782680,2,4,,,2,Worldforged
782682,2,4,,,2,Worldforged
782684,2,4,,,2,Worldforged
782686,2,4,,,2,Worldforged
782688,2,4,,,2,Worldforged
782690,2,4,,,2,Worldforged
782692,2,4,,,2,Worldforged
782694,2,4,,,2,Worldforged
782696,2,4,,,2,Worldforged
782698,2,4,,,2,Worldforged
782700,2,4,,,2,Worldforged
782702,2,4,,,2,Worldforged
782704,2,4,,,2,Worldforged
782706,2,4,,,2,Worldforged
782708,2,4,,,2,Worldforged
782710,2,4,,,2,Worldforged
782712,2,4,,,2,Worldforged
782714,2,4,,,2,Worldforged
782716,2,4,,,2,Worldforged
782718,2,4,,,2,Worldforged
782720,2,4,,,2,Worldforged
782722,2,4,,,2,Worldforged
782724,2,4,,,2,Worldforged
782726,2,4,,,2,Worldforged
782730,2,4,,,2,Worldforged
782732,2,4,,,2,Worldforged
782734,2,4,,,2,Worldforged
782736,2,4,,,2,Worldforged
782738,2,4,,,2,Worldforged
782740,2,4,,,2,Worldforged
782742,2,4,,,2,Worldforged
782744,2,4,,,2,Worldforged
782746,2,4,,,2,Worldforged
782748,2,4,,,2,Worldforged
782750,2,4,,,2,Worldforged
782752,2,4,,,2,Worldforged
782810,2,4,,,2,Worldforged
782812,2,4,,,2,Worldforged
782814,2,4,,,2,Worldforged
782816,2,4,,,2,Worldforged
782818,2,4,,,2,Worldforged
782820,2,4,,,2,Worldforged
782824,2,4,,,2,Worldforged
782826,2,4,,,2,Worldforged
782830,2,4,,,2,Worldforged
782832,2,4,,,2,Worldforged
782834,2,4,,,2,Worldforged
782836,2,4,,,2,Worldforged
782838,2,4,,,2,Worldforged
782840,2,4,,,2,Worldforged
782842,2,4,,,2,Worldforged
782844,2,4,,,2,Worldforged
782846,2,4,,,2,Worldforged
782848,2,4,,,2,Worldforged
782850,2,4,,,2,Worldforged
782852,2,4,,,2,Worldforged
782854,2,4,,,2,Worldforged
782856,2,4,,,2,Worldforged
782860,2,4,,,2,Worldforged
782862,2,4,,,2,Worldforged
782864,2,4,,,2,Worldforged
782866,2,4,,,2,Worldforged
782868,2,4,,,2,Worldforged
782870,2,4,,,2,Worldforged
782872,2,4,,,2,Worldforged
782874,2,4,,,2,Worldforged
782876,2,4,,,2,Worldforged
782878,2,4,,,2,Worldforged
782880,2,4,,,2,Worldforged
782882,2,4,,,2,Worldforged
782884,2,4,,,2,Worldforged
782886,2,4,,,2,Worldforged
782888,2,4,,,2,Worldforged
782890,2,4,,,2,Worldforged
782894,2,4,,,2,Worldforged
782896,2,4,,,2,Worldforged
782898,2,4,,,2,Worldforged
782900,2,4,,,2,Worldforged
782902,2,4,,,2,Worldforged
782904,2,4,,,2,Worldforged
782906,2,4,,,2,Worldforged
782908,2,4,,,2,Worldforged
782910,2,4,,,2,Worldforged
782912,2,4,,,2,Worldforged
782914,2,4,,,2,Worldforged
782916,2,4,,,2,Worldforged
782918,2,4,,,2,Worldforged
782920,2,4,,,2,Worldforged
782922,2,4,,,2,Worldforged
782924,2,4,,,2,Worldforged
782926,2,4,,,2,Worldforged
782928,2,4,,,2,Worldforged
782930,2,4,,,2,Worldforged
782932,2,4,,,2,Worldforged
782934,2,4,,,2,Worldforged
782936,2,4,,,2,Worldforged
782938,2,4,,,2,Worldforged
782940,2,4,,,2,Worldforged
782942,2,4,,,2,Worldforged
782944,2,4,,,2,Worldforged
782946,2,4,,,2,Worldforged
782948,2,4,,,2,Worldforged
782950,2,4,,,2,Worldforged
782952,2,4,,,2,Worldforged
782954,2,4,,,2,Worldforged
782956,2,4,,,2,Worldforged
782958,2,4,,,2,Worldforged
782960,2,4,,,2,Worldforged
782962,2,4,,,2,Worldforged
782964,2,4,,,2,Worldforged
782966,2,4,,,2,Worldforged
782968,2,4,,,2,Worldforged
782970,2,4,,,2,Worldforged
782972,2,4,,,2,Worldforged
782974,2,4,,,2,Worldforged
782976,2,4,,,2,Worldforged
782978,2,4,,,2,Worldforged
782980,2,4,,,2,Worldforged
782982,2,4,,,2,Worldforged
782984,2,4,,,2,Worldforged
782986,2,4,,,2,Worldforged
782988,2,4,,,2,Worldforged
782990,2,4,,,2,Worldforged
782992,2,4,,,2,Worldforged
782994,2,4,,,2,Worldforged
782996,2,4,,,2,Worldforged
782998,2,4,,,2,Worldforged
783000,2,4,,,2,Worldforged
783002,2,4,,,2,Worldforged
783004,2,4,,,2,Worldforged
783006,2,4,,,2,Worldforged
783008,2,4,,,2,Worldforged
783010,2,4,,,2,Worldforged
783012,2,4,,,2,Worldforged
783014,2,4,,,2,Worldforged
783016,2,4,,,2,Worldforged
783018,2,4,,,2,Worldforged
783020,2,4,,,2,Worldforged
783022,2,4,,,2,Worldforged
783024,2,4,,,2,Worldforged
783026,2,4,,,2,Worldforged
783030,2,4,,,2,Worldforged
783032,2,4,,,2,Worldforged
783034,2,4,,,2,Worldforged
783036,2,4,,,2,Worldforged
783038,2,4,,,2,Worldforged
783040,2,4,,,2,Worldforged
783042,2,4,,,2,Worldforged
783044,2,4,,,2,Worldforged
783046,2,4,,,2,Worldforged
783048,2,4,,,2,Worldforged
783050,2,4,,,2,Worldforged
783052,2,4,,,2,Worldforged
783367,2,4,,,2,Worldforged
783369,2,4,,,2,Worldforged
783381,2,4,,,2,Worldforged
783383,2,4,,,2,Worldforged
878939,0,3,,0.5,3,Wind Rager
902129,0,19,2,0.69,62,Verdant Convergence
903060,0,20,,,6,Frost Shot
903060,2,162,,,50,Frost Shot
903061,0,32,,,10,Frost Shot
903061,2,162,,,50,Frost Shot
903062,0,46,,,14,Frost Shot
903062,2,179,,,55,Frost Shot
903063,0,65,,,20,Frost Shot
903063,2,195,,,60,Frost Shot
903064,0,95,,,29,Frost Shot
903064,2,195,,,60,Frost Shot
903065,0,228,,,70,Frost Shot
903065,2,212,,,65,Frost Shot
903066,0,420,,,129,Frost Shot
903066,2,228,,,70,Frost Shot
903067,0,533,,,164,Frost Shot
903067,2,228,,,70,Frost Shot
903068,0,20,,,6,Holy Shot
903068,2,162,,,50,Holy Shot
903069,0,32,,,10,Holy Shot
903069,2,162,,,50,Holy Shot
903070,0,46,,,14,Holy Shot
903070,2,179,,,55,Holy Shot
903071,0,65,,,20,Holy Shot
903071,2,195,,,60,Holy Shot
903072,0,95,,,29,Holy Shot
903072,2,195,,,60,Holy Shot
903073,0,228,,,70,Holy Shot
903073,2,212,,,65,Holy Shot
903074,0,420,,,129,Holy Shot
903074,2,228,,,70,Holy Shot
903075,0,533,,,164,Holy Shot
903075,2,228,,,70,Holy Shot
903076,0,20,,,6,Flare Shot
903076,2,162,,,50,Flare Shot
903077,0,32,,,10,Flare Shot
903077,2,162,,,50,Flare Shot
903078,0,46,,,14,Flare Shot
903078,2,179,,,55,Flare Shot
903079,0,65,,,20,Flare Shot
903079,2,195,,,60,Flare Shot
903080,0,95,,,29,Flare Shot
903080,2,195,,,60,Flare Shot
903081,0,228,,,70,Flare Shot
903081,2,212,,,65,Flare Shot
903082,0,420,,,129,Flare Shot
903082,2,228,,,70,Flare Shot
903083,0,533,,,164,Flare Shot
903083,2,228,,,70,Flare Shot
903092,0,20,,,6,Locust Shot
903092,2,162,,,50,Locust Shot
903093,0,32,,,10,Locust Shot
903093,2,162,,,50,Locust Shot
903094,0,46,,,14,Locust Shot
903094,2,179,,,55,Locust Shot
903095,0,65,,,20,Locust Shot
903095,2,195,,,60,Locust Shot
903096,0,95,,,29,Locust Shot
903096,2,195,,,60,Locust Shot
903097,0,228,,,70,Locust Shot
903097,2,212,,,65,Locust Shot
903098,0,420,,,129,Locust Shot
903098,2,228,,,70,Locust Shot
903099,0,533,,,164,Locust Shot
903099,2,228,,,70,Locust Shot
903100,0,8,,1.014,6,Arcane Slam
903101,0,13,,1.352,10,Arcane Slam
903102,0,18,,1.69,14,Arcane Slam
903103,0,27,,2.028,21,Arcane Slam
903104,0,36,,2.366,28,Arcane Slam
903105,0,66,,2.704,51,Arcane Slam
903106,0,88,,3.042,68,Arcane Slam
903107,0,118,,3.38,91,Arcane Slam
903108,0,186,,3.718,143,Arcane Slam
903109,0,212,,4.056,163,Arcane Slam
903110,0,8,,1.014,6,Shadow Slam
903111,0,13,,1.352,10,Shadow Slam
903112,0,18,,1.69,14,Shadow Slam
903113,0,27,,2.028,21,Shadow Slam
903114,0,36,,2.366,28,Shadow Slam
903115,0,66,,2.704,51,Shadow Slam
903116,0,88,,3.042,68,Shadow Slam
903117,0,118,,3.38,91,Shadow Slam
903118,0,186,,3.718,143,Shadow Slam
903119,0,212,,4.056,163,Shadow Slam
903120,0,8,,1.014,6,Burning Slam
903121,0,13,,1.352,10,Burning Slam
903122,0,18,,1.69,14,Burning Slam
903123,0,27,,2.028,21,Burning Slam
903124,0,36,,2.366,28,Burning Slam
903125,0,66,,2.704,51,Burning Slam
903126,0,88,,3.042,68,Burning Slam
903127,0,118,,3.38,91,Burning Slam
903128,0,186,,3.718,143,Burning Slam
903129,0,212,,4.056,163,Burning Slam
903130,0,8,,1.014,6,Frozen Slam
903131,0,13,,1.352,10,Frozen Slam
903132,0,18,,1.69,14,Frozen Slam
903133,0,27,,2.028,21,Frozen Slam
903134,0,36,,2.366,28,Frozen Slam
903135,0,66,,2.704,51,Frozen Slam
903136,0,88,,3.042,68,Frozen Slam
903137,0,118,,3.38,91,Frozen Slam
903138,0,186,,3.718,143,Frozen Slam
903139,0,212,,4.056,163,Frozen Slam
903140,0,8,,1.014,6,Storm Slam
903141,0,13,,1.352,10,Storm Slam
903142,0,18,,1.69,14,Storm Slam
903143,0,27,,2.028,21,Storm Slam
903144,0,36,,2.366,28,Storm Slam
903145,0,66,,2.704,51,Storm Slam
903146,0,88,,3.042,68,Storm Slam
903147,0,118,,3.38,91,Storm Slam
903148,0,186,,3.718,143,Storm Slam
903149,0,212,,4.056,163,Storm Slam
903150,1,72,,,60,Manareaver
903158,1,72,,,60,Dawnreaver
903166,1,72,,,60,Duskreaver
903174,1,72,,,60,Frostreaver
903242,1,122,,,65,Slam
903243,1,122,,,65,Slam
903244,1,122,,,65,Slam
903245,1,122,,,65,Slam
903246,1,122,,,65,Slam
903247,1,122,,,65,Slam
907080,0,165,,,100,Mana Lash
907100,0,165,,,100,Void Lash
907120,0,165,,,100,Light Lash
907540,1,98,,,78,Breakers
907541,1,98,,,78,Breakers
907542,1,98,,,78,Breakers
907543,1,98,,,78,Breakers
907544,1,98,,,78,Breakers
907545,1,98,,,78,Breakers
907546,1,98,,,78,Breakers
907547,1,98,,,78,Breakers
907548,1,98,,,78,Breakers
907560,1,98,,,78,Breakers
907561,1,98,,,78,Breakers
907562,1,98,,,78,Breakers
907563,1,98,,,78,Breakers
907564,1,98,,,78,Breakers
907565,1,98,,,78,Breakers
907566,1,98,,,78,Breakers
907567,1,98,,,78,Breakers
907568,1,98,,,78,Breakers
907600,1,98,,,78,Breakers
907601,1,98,,,78,Breakers
907602,1,98,,,78,Breakers
907603,1,98,,,78,Breakers
907604,1,98,,,78,Breakers
907605,1,98,,,78,Breakers
907606,1,98,,,78,Breakers
907607,1,98,,,78,Breakers
907608,1,98,,,78,Breakers
907620,0,81,,,65,Chasers
907640,0,81,,,65,Chasers
907680,0,81,,,65,Chasers
907860,1,72,,,60,Flamereaver
907861,1,72,,,60,Stormreaver
907862,0,165,,,100,Rime Lash
907870,0,165,,,100,Lightning Lash
907906,0,8,,1.014,6,Brilliant Slam
907907,0,13,,1.352,10,Brilliant Slam
907908,0,18,,1.69,14,Brilliant Slam
907909,0,27,,2.028,21,Brilliant Slam
907910,0,36,,2.366,28,Brilliant Slam
907911,0,66,,2.704,51,Brilliant Slam
907912,0,88,,3.042,68,Brilliant Slam
907913,0,118,,3.38,91,Brilliant Slam
907914,0,186,,3.718,143,Brilliant Slam
907915,0,212,,4.056,163,Brilliant Slam
907916,0,20,,,6,Mystic Shot
907916,2,162,,,50,Mystic Shot
907917,0,32,,,10,Mystic Shot
907917,2,162,,,50,Mystic Shot
907918,0,46,,,14,Mystic Shot
907918,2,179,,,55,Mystic Shot
907919,0,65,,,20,Mystic Shot
907919,2,195,,,60,Mystic Shot
907920,0,95,,,29,Mystic Shot
907920,2,195,,,60,Mystic Shot
907921,0,228,,,70,Mystic Shot
907921,2,212,,,65,Mystic Shot
907922,0,420,,,129,Mystic Shot
907922,2,228,,,70,Mystic Shot
907923,0,533,,,164,Mystic Shot
907923,2,228,,,70,Mystic Shot
910540,1,172,,,65,Blazing Multi-Shot
910541,0,8,,,7,Blazing Multi-Shot
910541,1,172,,,65,Blazing Multi-Shot
910542,0,16,,,13,Blazing Multi-Shot
910542,1,172,,,65,Blazing Multi-Shot
910543,0,24,,,20,Blazing Multi-Shot
910543,1,172,,,65,Blazing Multi-Shot
910544,0,31,,,26,Blazing Multi-Shot
910544,1,172,,,65,Blazing Multi-Shot
910545,0,47,,,39,Blazing Multi-Shot
910545,1,172,,,65,Blazing Multi-Shot
910546,0,71,,,59,Blazing Multi-Shot
910546,1,172,,,65,Blazing Multi-Shot
910547,0,94,,,78,Blazing Multi-Shot
910547,1,172,,,65,Blazing Multi-Shot
910560,1,172,,,65,Glacial Multi-Shot
910561,0,8,,,7,Glacial Multi-Shot
910561,1,172,,,65,Glacial Multi-Shot
910562,0,16,,,13,Glacial Multi-Shot
910562,1,172,,,65,Glacial Multi-Shot
910563,0,24,,,20,Glacial Multi-Shot
910563,1,172,,,65,Glacial Multi-Shot
910564,0,31,,,26,Glacial Multi-Shot
910564,1,172,,,65,Glacial Multi-Shot
910565,0,47,,,39,Glacial Multi-Shot
910565,1,172,,,65,Glacial Multi-Shot
910566,0,71,,,59,Glacial Multi-Shot
910566,1,172,,,65,Glacial Multi-Shot
910567,0,94,,,78,Glacial Multi-Shot
910567,1,172,,,65,Glacial Multi-Shot
910580,1,172,,,65,Storm Multi-Shot
910581,0,8,,,7,Storm Multi-Shot
910581,1,172,,,65,Storm Multi-Shot
910582,0,16,,,13,Storm Multi-Shot
910582,1,172,,,65,Storm Multi-Shot
910583,0,24,,,20,Storm Multi-Shot
910583,1,172,,,65,Storm Multi-Shot
910584,0,31,,,26,Storm Multi-Shot
910584,1,172,,,65,Storm Multi-Shot
910585,0,47,,,39,Storm Multi-Shot
910585,1,172,,,65,Storm Multi-Shot
910586,0,71,,,59,Storm Multi-Shot
910586,1,172,,,65,Storm Multi-Shot
910587,0,94,,,78,Storm Multi-Shot
910587,1,172,,,65,Storm Multi-Shot
910600,1,172,,,65,Void Multi-Shot
910601,0,8,,,7,Void Multi-Shot
910601,1,172,,,65,Void Multi-Shot
910602,0,16,,,13,Void Multi-Shot
910602,1,172,,,65,Void Multi-Shot
910603,0,24,,,20,Void Multi-Shot
910603,1,172,,,65,Void Multi-Shot
910604,0,31,,,26,Void Multi-Shot
910604,1,172,,,65,Void Multi-Shot
910605,0,47,,,39,Void Multi-Shot
910605,1,172,,,65,Void Multi-Shot
910606,0,71,,,59,Void Multi-Shot
910606,1,172,,,65,Void Multi-Shot
910607,0,94,,,78,Void Multi-Shot
910607,1,172,,,65,Void Multi-Shot
910620,1,172,,,65,Righteous Multi-Shot
910621,0,8,,,7,Righteous Multi-Shot
910621,1,172,,,65,Righteous Multi-Shot
910622,0,16,,,13,Righteous Multi-Shot
910622,1,172,,,65,Righteous Multi-Shot
910623,0,24,,,20,Righteous Multi-Shot
910623,1,172,,,65,Righteous Multi-Shot
910624,0,31,,,26,Righteous Multi-Shot
910624,1,172,,,65,Righteous Multi-Shot
910625,0,47,,,39,Righteous Multi-Shot
910625,1,172,,,65,Righteous Multi-Shot
910626,0,71,,,59,Righteous Multi-Shot
910626,1,172,,,65,Righteous Multi-Shot
910627,0,94,,,78,Righteous Multi-Shot
910627,1,172,,,65,Righteous Multi-Shot
910640,1,172,,,65,Magic Multi-Shot
910641,0,8,,,7,Magic Multi-Shot
910641,1,172,,,65,Magic Multi-Shot
910642,0,16,,,13,Magic Multi-Shot
910642,1,172,,,65,Magic Multi-Shot
910643,0,24,,,20,Magic Multi-Shot
910643,1,172,,,65,Magic Multi-Shot
910644,0,31,,,26,Magic Multi-Shot
910644,1,172,,,65,Magic Multi-Shot
910645,0,47,,,39,Magic Multi-Shot
910645,1,172,,,65,Magic Multi-Shot
910646,0,71,,,59,Magic Multi-Shot
910646,1,172,,,65,Magic Multi-Shot
910647,0,94,,,78,Magic Multi-Shot
910647,1,172,,,65,Magic Multi-Shot
911242,0,4,,,2,Weak one rank of a talent
912281,0,3,,,2,One rank of five
912700,0,2,,,1,One rank of five
912700,1,2,,,1,One rank of five
913120,1,63,,,25,Blazing Bloodstrike
913121,1,63,,,25,Blazing Bloodstrike
913122,1,63,,,25,Blazing Bloodstrike
913123,1,63,,,25,Blazing Bloodstrike
913124,1,63,,,25,Blazing Bloodstrike
913125,1,63,,,25,Blazing Bloodstrike
913126,1,63,,,25,Blazing Bloodstrike
913127,1,63,,,25,Blazing Bloodstrike
913128,1,63,,,25,Blazing Bloodstrike
913129,1,63,,,25,Blazing Bloodstrike
913130,1,63,,,25,Blazing Bloodstrike
913131,1,63,,,25,Blazing Bloodstrike
913132,1,63,,,25,Freezing Bloodstrike
913133,1,63,,,25,Freezing Bloodstrike
913134,1,63,,,25,Freezing Bloodstrike
913135,1,63,,,25,Freezing Bloodstrike
913136,1,63,,,25,Freezing Bloodstrike
913137,1,63,,,25,Freezing Bloodstrike
913138,1,63,,,25,Freezing Bloodstrike
913139,1,63,,,25,Freezing Bloodstrike
913140,1,63,,,25,Freezing Bloodstrike
913141,1,63,,,25,Freezing Bloodstrike
913142,1,63,,,25,Freezing Bloodstrike
913143,1,63,,,25,Freezing Bloodstrike
913144,1,63,,,25,Thundering Bloodstrike
913145,1,63,,,25,Thundering Bloodstrike
913146,1,63,,,25,Thundering Bloodstrike
913147,1,63,,,25,Thundering Bloodstrike
913148,1,63,,,25,Thundering Bloodstrike
913149,1,63,,,25,Thundering Bloodstrike
913150,1,63,,,25,Thundering Bloodstrike
913151,1,63,,,25,Thundering Bloodstrike
913152,1,63,,,25,Thundering Bloodstrike
913153,1,63,,,25,Thundering Bloodstrike
913154,1,63,,,25,Thundering Bloodstrike
913155,1,63,,,25,Thundering Bloodstrike
913156,1,63,,,25,Shadowy Bloodstrike
913157,1,63,,,25,Shadowy Bloodstrike
913158,1,63,,,25,Shadowy Bloodstrike
913159,1,63,,,25,Shadowy Bloodstrike
913160,1,63,,,25,Shadowy Bloodstrike
913161,1,63,,,25,Shadowy Bloodstrike
913162,1,63,,,25,Shadowy Bloodstrike
913163,1,63,,,25,Shadowy Bloodstrike
913164,1,63,,,25,Shadowy Bloodstrike
913165,1,63,,,25,Shadowy Bloodstrike
913166,1,63,,,25,Shadowy Bloodstrike
913167,1,63,,,25,Shadowy Bloodstrike
913168,1,63,,,25,Brilliant Bloodstrike
913169,1,63,,,25,Brilliant Bloodstrike
913170,1,63,,,25,Brilliant Bloodstrike
913171,1,63,,,25,Brilliant Bloodstrike
913172,1,63,,,25,Brilliant Bloodstrike
913173,1,63,,,25,Brilliant Bloodstrike
913174,1,63,,,25,Brilliant Bloodstrike
913175,1,63,,,25,Brilliant Bloodstrike
913176,1,63,,,25,Brilliant Bloodstrike
913177,1,63,,,25,Brilliant Bloodstrike
913178,1,63,,,25,Brilliant Bloodstrike
913179,1,63,,,25,Brilliant Bloodstrike
913180,1,63,,,25,Mystic Bloodstrike
913181,1,63,,,25,Mystic Bloodstrike
913182,1,63,,,25,Mystic Bloodstrike
913183,1,63,,,25,Mystic Bloodstrike
913184,1,63,,,25,Mystic Bloodstrike
913185,1,63,,,25,Mystic Bloodstrike
913186,1,63,,,25,Mystic Bloodstrike
913187,1,63,,,25,Mystic Bloodstrike
913188,1,63,,,25,Mystic Bloodstrike
913189,1,63,,,25,Mystic Bloodstrike
913190,1,63,,,25,Mystic Bloodstrike
913191,1,63,,,25,Mystic Bloodstrike
913192,1,81,,,50,Flame Siphon
913193,1,81,,,50,Flame Siphon
913194,1,81,,,50,Flame Siphon
913195,1,81,,,50,Flame Siphon
913196,1,81,,,50,Flame Siphon
913197,1,81,,,50,Flame Siphon
913198,1,81,,,50,Flame Siphon
913199,1,81,,,50,Flame Siphon
913200,1,81,,,50,Flame Siphon
913201,1,81,,,50,Flame Siphon
913202,1,81,,,50,Frost Siphon
913203,1,81,,,50,Frost Siphon
913204,1,81,,,50,Frost Siphon
913205,1,81,,,50,Frost Siphon
913206,1,81,,,50,Frost Siphon
913207,1,81,,,50,Frost Siphon
913208,1,81,,,50,Frost Siphon
913209,1,81,,,50,Frost Siphon
913210,1,81,,,50,Frost Siphon
913211,1,81,,,50,Frost Siphon
913212,1,81,,,50,Storm Siphon
913213,1,81,,,50,Storm Siphon
913214,1,81,,,50,Storm Siphon
913215,1,81,,,50,Storm Siphon
913216,1,81,,,50,Storm Siphon
913217,1,81,,,50,Storm Siphon
913218,1,81,,,50,Storm Siphon
913219,1,81,,,50,Storm Siphon
913220,1,81,,,50,Storm Siphon
913221,1,81,,,50,Storm Siphon
913222,1,81,,,50,Shadow Siphon
913223,1,81,,,50,Shadow Siphon
913224,1,81,,,50,Shadow Siphon
913225,1,81,,,50,Shadow Siphon
913226,1,81,,,50,Shadow Siphon
913227,1,81,,,50,Shadow Siphon
913228,1,81,,,50,Shadow Siphon
913229,1,81,,,50,Shadow Siphon
913230,1,81,,,50,Shadow Siphon
913231,1,81,,,50,Shadow Siphon
913232,1,81,,,50,Holy Siphon
913233,1,81,,,50,Holy Siphon
913234,1,81,,,50,Holy Siphon
913235,1,81,,,50,Holy Siphon
913236,1,81,,,50,Holy Siphon
913237,1,81,,,50,Holy Siphon
913238,1,81,,,50,Holy Siphon
913239,1,81,,,50,Holy Siphon
913240,1,81,,,50,Holy Siphon
913241,1,81,,,50,Holy Siphon
913242,1,81,,,50,Aether Siphon
913243,1,81,,,50,Aether Siphon
913244,1,81,,,50,Aether Siphon
913245,1,81,,,50,Aether Siphon
913246,1,81,,,50,Aether Siphon
913247,1,81,,,50,Aether Siphon
913248,1,81,,,50,Aether Siphon
913249,1,81,,,50,Aether Siphon
913250,1,81,,,50,Aether Siphon
913251,1,81,,,50,Aether Siphon
913306,1,81,,,65,Spikes
913307,1,81,,,65,Spikes
913308,1,81,,,65,Spikes
913309,1,81,,,65,Spikes
913310,1,81,,,65,Spikes
913311,1,81,,,65,Spikes
913312,1,81,,,65,Spikes
913313,1,81,,,65,Spikes
913314,1,81,,,65,Spikes
913315,1,81,,,65,Spikes
913316,1,81,,,65,Spikes
913317,1,81,,,65,Spikes
913318,1,81,,,65,Spikes
913319,1,81,,,65,Spikes
913320,1,81,,,65,Spikes
913321,1,81,,,65,Spikes
913322,1,81,,,65,Spikes
913323,1,81,,,65,Spikes
913324,1,81,,,65,Spikes
913325,1,81,,,65,Spikes
913326,1,81,,,65,Spikes
913327,1,81,,,65,Spikes
913328,1,81,,,65,Spikes
913329,1,81,,,65,Spikes
913330,1,81,,,65,Spikes
913331,1,81,,,65,Spikes
913332,1,81,,,65,Spikes
913333,1,81,,,65,Spikes
913334,1,81,,,65,Spikes
913335,1,81,,,65,Spikes
913336,1,81,,,65,Spikes
913337,1,81,,,65,Spikes
913338,1,81,,,65,Spikes
913339,1,81,,,65,Spikes
913340,1,81,,,65,Spikes
913341,1,81,,,65,Spikes
913706,0,2,,,1,One rank of five
913800,0,2,,,1,One rank of five
913800,1,3,,,2,One rank of five
914057,0,6,,,3,Weak one rank of a talent
914057,1,6,,,3,Weak one rank of a talent
914113,0,5,,,3,One rank of five
914113,1,10,,,6,One rank of five
914162,0,10,,,3,Weak one rank of a talent
914162,1,10,,,3,Weak one rank of a talent
914171,0,10,,,3,Weak one rank of a talent
914748,0,10,,,3,Weak one rank of a talent
914908,0,10,,,3,Weak one rank of a talent
914909,0,7,,,4,One rank of five
914909,1,7,,,4,One rank of five
915273,0,10,,,4,One rank of five
916035,0,6,,,2,One rank of five
916035,1,6,,,2,One rank of five
916035,2,5,,,3,One rank of five
916038,0,10,,,5,Weak one rank of a talent
916038,1,10,,,3,Weak one rank of a talent
916038,2,10,,,5,Weak one rank of a talent
916039,0,-5,,,-3,One rank of five
916173,0,-8,,,-5,One rank of five
916261,0,10,,,5,Weak one rank of a talent
916261,1,10,,,5,Weak one rank of a talent
916821,0,10,,,4,Weak one rank of a talent
916821,1,10,,,4,Weak one rank of a talent
916821,2,10,,,4,Weak one rank of a talent
916858,1,10,,,4,Weak one rank of a talent
916896,0,6,,,2,Weak one rank of a talent
916896,1,6,,,2,Weak one rank of a talent
916934,0,-20,,,-10,One rank of five
916934,1,-2,,,-1,One rank of five
916947,2,10,,,4,Weak one rank of a talent
916998,0,6,,,2,Weak one rank of a talent
916998,1,6,,,2,Weak one rank of a talent
917074,0,3,,,2,One rank of five
917104,0,2,,,1,One rank of five
917104,1,2,,,1,One rank of five
917778,0,6,,,3,Weak one rank of a talent
917778,1,6,,,3,Weak one rank of a talent
917810,0,6,,,2,Talent
917810,1,2,,,1,Talent
917815,0,10,,,3,Weak one rank of a talent
917815,1,10,,,3,Weak one rank of a talent
918427,0,3,,,2,One rank of five
918769,0,10,,,4,One rank of five
918769,1,7,,,4,One rank of five
918827,0,7,,,3,Weak one rank of a talent
919181,0,2,,,1,One rank of five
919426,0,2,,,1,One rank of five
919454,0,10,,,4,Weak one rank of a talent
919461,0,6,,,4,Weak one rank of a talent
919461,1,6,,,4,Weak one rank of a talent
919464,0,10,,,6,Weak one rank of a talent
919464,1,10,,,6,Weak one rank of a talent
919485,0,8,,,5,One rank of five
919552,0,3,,,2,One rank of five
919552,1,3,,,2,One rank of five
919585,0,2,,,1,One rank of five
919585,1,2,,,1,One rank of five
919616,0,10,,,3,One rank of five
919616,1,10,,,3,One rank of five
919616,2,-5000,,,-3000,One rank of five
920096,0,2,,,1,One rank of five
920177,0,3,,,2,One rank of five
920224,0,6,,,5,Weak one rank of a talent
920224,1,6,,,5,Weak one rank of a talent
920237,0,6,,,2,Weak one rank of a talent
920259,0,2,,,1,One rank of five
920264,0,2,,,1,One rank of five
924968,0,-7,,,-4,One rank of five
927900,0,-2,,,-1,One rank of five
929206,0,6,,,2,Weak one rank of a talent
929206,1,6,,,2,Weak one rank of a talent
929598,0,10,,,2,Weak one rank of a talent
929598,1,10,,,2,Weak one rank of a talent
929721,0,10,,,4,Weak one rank of a talent
930242,0,3,,,2,One rank of five
930872,0,10,,,2,Weak one rank of a talent
931679,0,6,,,4,Affected targets
935446,0,7,,,4,Weak one rank of a talent
947220,0,10,,,5,Weak one rank of a talent
947586,0,3,,,2,One rank of five
947586,1,3,,,2,One rank of five
947586,2,3,,,2,One rank of five
948488,0,10,,,5,Weak one rank of a talent
951632,0,6,,,4,Weak one rank of a talent
951632,2,6,,,4,Weak one rank of a talent
953241,0,6,,,2,Affected targets
953298,0,6,,,2,Affected targets
954046,0,13,,,20,Overloaded Froststorm
954048,0,,,2.99,1,Overloaded Froststorm
954049,0,,,0.9,1,Astral Tempest
954250,0,37,12,0.96,147,Dragon Roar
954253,0,3,,,50,Dragon Fury
954289,0,5,,,20,Draconic Might
954289,1,0,,,-8,Draconic Might
954587,1,195,,,150,Frenzy Shot
954716,0,46,15,0.96,183,Dragon Roar
954717,0,55,18,0.96,219,Dragon Roar
954718,0,64,21,0.96,255,Dragon Roar
954719,0,73,24,0.96,291,Dragon Roar
954720,0,73,24,0.96,291,Dragon Roar
954728,1,260,,,200,Frenzy Shot
954729,1,325,,,250,Frenzy Shot
954730,1,390,,,300,Frenzy Shot
954731,1,455,,,350,Frenzy Shot
954732,1,455,,,350,Frenzy Shot
954733,1,455,,,350,Frenzy Shot
956333,1,4,,,3,Weak one rank of a talent
956333,2,4,,,3,Weak one rank of a talent
956927,0,6,,,3,Weak one rank of a talent
957810,0,3,,,2,One rank of five
957810,1,2,,,1,One rank of five
957810,2,2,,,1,One rank of five
963370,1,6,,,3,Weak one rank of a talent
963370,2,6,,,3,Weak one rank of a talent
963625,0,10,,,3,Weak one rank of a talent
965304,0,100,,,50,Extra hit
965308,0,,,0.6,,Round four
965308,1,,,0.9,,Round four
965316,0,70,15,,174,Wild Felfire
965365,0,6,,,2,Weak one rank of a talent
965825,0,25,,,40,Holy Radiance
965826,0,15,,,25,Holy Radiance
965858,1,-1000,,,-3000,Holy Ascension
965860,1,10,,,100,Holy Ascension
965910,0,10,,,2,Weak one rank of a talent
965910,1,10,,,2,Weak one rank of a talent
966051,0,6,,,3,Affected targets
966252,2,25,,,50,Holy Ascension
975601,0,-12000,,,-10000,Hasty
975602,0,-10000,,,-5000,Hasty
975605,0,-4000,,,-2000,Hasty
975608,0,-12000,,,-10000,Hasty
975613,0,-12000,,,-10000,Hasty
975618,0,-10000,,,-5000,Hasty
977703,0,225,,7.5,315,Crush
977714,0,460,4,9.2,1841,Shadowseer
977715,2,1,,,4,Pure Shadow
977718,0,510,,,85,Primordial Fury
977718,1,4,,,2,Extra hit
977818,0,1,,,2,Razor Claws
978629,0,5,,,20,Arcane Gunslinger
978630,0,2,,,3,Midnight Flames
978630,1,10,,,20,Midnight Flames
978630,2,4,,,8,Midnight Flames
978633,0,5,,,10,Midnight Flames
978688,1,10,,,25,Arcane Gunslinger
978703,0,,,3,,Round four
978703,1,,,3,,Round four
978715,0,15,,,7,Round four
978743,0,82,,2.0,41,Extra hit
978840,1,170,,,201,Thunder Slam
978872,0,10,,,33,Arcane Gunslinger
978939,2,15,,,50,Wind Rager
979103,0,,,3.6,1,Extra hit
979724,0,10,,,3,Weak against affected targets
979913,1,187,,,221,Thunder Slam
979914,1,204,,,241,Thunder Slam
979915,1,221,,,261,Thunder Slam
979916,1,238,,,281,Thunder Slam
979917,1,255,,,301,Thunder Slam
979918,1,340,,,401,Thunder Slam
979919,1,340,,,401,Thunder Slam
980695,0,9,,6.0,3,Frozen Chaos
982000,0,10,,,5,Affected targets
982001,0,10,,,5,Affected targets
982006,0,10,,,8,Weak against affected targets
982007,0,10,,,5,Affected targets
982008,0,10,,,7,Weak against affected targets
982009,0,10,,,5,Affected targets
982010,0,10,,,5,Affected targets
982011,0,10,,,4,Affected targets
982012,0,10,,,5,Affected targets
982013,0,10,,,4,Affected targets
982014,0,10,,,4,Affected targets
982015,0,10,,,8,Weak against affected targets
982016,0,10,,,5,Affected targets
982017,0,10,,,7,Weak against affected targets
982018,0,10,,,5,Affected targets
982019,0,10,,,3,Affected targets
982020,0,10,,,5,Affected targets
982021,0,10,,,5,Affected targets
982022,0,10,,,5,Affected targets
982026,0,10,,,4,Affected targets
982027,0,10,,,5,Affected targets
982028,0,10,,,5,Affected targets
982029,0,10,,,7,Weak against affected targets
982030,0,10,,,5,Affected targets
982031,0,10,,,2,Affected targets
982032,0,10,,,5,Affected targets
982034,0,10,,,3,Affected targets
982037,0,10,,,6,Weak against affected targets
982038,0,10,,,5,Affected targets
982039,0,10,,,6,Weak against affected targets
982040,0,10,,,6,Weak against affected targets
982042,0,10,,,5,Affected targets
982043,0,10,,,3,Affected targets
982044,0,10,,,5,Affected targets
982046,0,10,,,7,Weak against affected targets
982047,0,10,,,6,Weak against affected targets
982050,0,10,,,7,Weak against affected targets
982051,0,10,,,5,Affected targets
982052,0,10,,,5,Affected targets
982054,0,10,,,4,Affected targets
982055,0,10,,,6,Weak against affected targets
982057,0,10,,,5,Affected targets
982058,0,10,,,5,Affected targets
982059,0,10,,,5,Affected targets
982060,0,10,,,5,Affected targets
982061,0,10,,,3,Affected targets
982062,0,10,,,4,Affected targets
982063,0,10,,,7,Weak against affected targets
982064,0,10,,,5,Affected targets
982065,0,10,,,5,Affected targets
982066,0,10,,,5,Affected targets
982067,0,10,,,8,Weak against affected targets
982068,0,10,,,6,Weak against affected targets
982069,0,10,,,5,Affected targets
982070,0,10,,,5,Affected targets
982071,0,10,,,8,Weak against affected targets
982072,0,10,,,5,Affected targets
982073,0,10,,,4,Affected targets
982074,0,10,,,5,Affected targets
982075,0,10,,,5,Affected targets
982076,0,10,,,7,Weak against affected targets
982077,0,10,,,5,Affected targets
982078,0,10,,,5,Affected targets
982079,0,10,,,7,Weak against affected targets
982080,0,10,,,5,Affected targets
982086,0,10,,,5,Affected targets
982087,0,10,,,5,Affected targets
982090,0,10,,,7,Weak against affected targets
982091,0,10,,,6,Weak against affected targets
982092,0,10,,,8,Weak against affected targets
982093,0,10,,,5,Affected targets
982094,0,10,,,7,Weak against affected targets
982095,0,10,,,4,Affected targets
982096,0,10,,,5,Affected targets
982097,0,10,,,7,Weak against affected targets
982098,0,10,,,7,Weak against affected targets
982099,0,10,,,3,Affected targets
982100,0,10,,,4,Affected targets
982101,0,10,,,4,Affected targets
982102,0,10,,,5,Affected targets
982103,0,10,,,5,Affected targets
982104,0,10,,,5,Affected targets
982106,0,10,,,3,Affected targets
982108,0,10,,,8,Weak against affected targets
982109,0,10,,,7,Weak against affected targets
982110,0,10,,,4,Affected targets
982111,0,10,,,4,Affected targets
982113,0,10,,,5,Weak against affected targets
982114,0,10,,,5,Affected targets
982115,0,10,,,7,Weak against affected targets
982117,0,10,,,4,Affected targets
982118,0,10,,,6,Weak against affected targets
982119,0,10,,,5,Affected targets
982120,0,10,,,4,Affected targets
982121,0,10,,,3,Affected targets
982122,0,10,,,4,Affected targets
982123,0,10,,,5,Affected targets
982124,0,10,,,4,Affected targets
982125,0,10,,,4,Affected targets
982126,0,10,,,3,Affected targets
982128,0,10,,,4,Affected targets
982130,0,10,,,8,Weak against affected targets
982132,1,10,,,1,Weak against affected targets
982133,0,10,,,5,Affected targets
982134,0,10,,,6,Weak against affected targets
982135,0,10,,,5,Affected targets
982137,0,10,,,3,Affected targets
982138,0,10,,,4,Affected targets
982139,0,10,,,5,Affected targets
982141,0,10,,,4,Affected targets
982142,0,10,,,3,Affected targets
982143,0,10,,,8,Weak against affected targets
982144,0,10,,,5,Affected targets
982145,0,10,,,5,Affected targets
982146,0,10,,,4,Affected targets
982147,0,10,,,6,Weak against affected targets
982148,0,10,,,7,Weak against affected targets
982149,0,10,,,7,Weak against affected targets
982150,0,10,,,5,Affected targets
982151,0,10,,,4,Affected targets
982152,0,10,,,6,Weak against affected targets
982811,0,4,,,10,Curse of Arugal
982811,1,4,,,10,Curse of Arugal
982812,0,2,,0.42,7,Curse of Arugal
983121,0,66,,2,33,Devour Mind
983122,0,118,,,59,Devour Mind
983123,0,170,,,85,Devour Mind
983124,0,234,,,117,Devour Mind
983125,0,306,,,153,Devour Mind
983126,0,390,,,195,Devour Mind
983127,0,466,,,233,Devour Mind
983128,0,490,,,245,Devour Mind
983129,0,594,,,297,Devour Mind
983843,0,25,,,50,Holy Ascension
983844,0,5,,,10,Holy Ascension
983855,1,145,,,500,Battle Fervor
983905,0,9,12,2.4,3,Unbounded Deathbringer
983978,1,50,,,0,Cataclysm
983979,1,65,,,8,Cataclysm
983993,0,10,,,30,Holy Ascension
984015,1,7,,,0,Cataclysm
984016,1,2,,,0,Cataclysm
984017,1,17,,,0,Cataclysm
984023,1,32,,,0,Cataclysm
984162,0,10,,,62,Fel Corruption
984162,1,-15,,,-35,Fel Corruption
984666,0,5,,,20,Winter's Mantle
984926,1,35,,,20,Whole builds
986409,1,350,,,100,Weak pieces
987025,0,-10,,,-5,Hasty
987026,0,-10,,,-5,Concentrated
987029,0,6,,,3,Focused
990017,0,3,,0.55,6,Wrath of the Plague
990022,0,12,,,22,Harbinger of Pestilence
990115,0,15,,,55,Razor Claws
990201,2,30,,,85,Elemental Lord
990202,2,30,,,85,Elemental Lord
990203,2,30,,,85,Elemental Lord
990204,0,15,,,30,Elemental Lord
990204,1,5,,,15,Elemental Lord
990205,0,-49,,9.2,-99,Elemental Lord
991294,0,66,,2,33,Devour Mind
997050,0,15,,,30,Gunslinger's Strike
997050,1,30,,,60,Gunslinger's Strike
997060,0,2,,1.95,3,Arcane Thunder Seer
997177,0,60,7,0.8,284,Shattered Veil
997401,0,5,,,20,Winter's Mantle
997403,0,5,,,20,Gathering Will
997429,0,50,,,300,Pirate's Flurry
1093495,0,4,,,2,Powerful
1093501,0,4,,,2,Critical
1093505,0,-660,,,-330,Hasty
1093508,0,10,,,2,Brutal
1102948,0,66,16,2.825,53,Scorch
1105676,0,34,9,1.988,27,Searing Pain
1108444,0,96,21,3.513,77,Scorch
1108445,0,125,26,3.812,100,Scorch
1108446,0,166,34,4.112,133,Scorch
1110205,0,202,39,2.125,162,Scorch
1110206,0,250,50,2.375,200,Scorch
1110207,0,291,54,2.625,233,Scorch
1117919,0,74,16,2.825,59,Searing Pain
1117920,0,108,24,3.3,86,Searing Pain
1117921,0,152,31,3.475,122,Searing Pain
1117922,0,198,39,2.125,158,Searing Pain
1117923,0,255,46,2.5,204,Searing Pain
1119510,0,25,,,10,Weak pieces
1127073,0,336,61,2.875,269,Scorch
1127074,0,381,71,3.125,305,Scorch
1127210,0,304,56,3,243,Searing Pain
1130459,0,338,64,3.5,270,Searing Pain
1134960,0,8,,,4,Mastery
1134960,1,8,,,4,Mastery
1134961,1,10,,,5,Mastery
1134962,0,8,,,4,Mastery
1134962,1,16,,,8,Mastery
1134963,0,20,,,10,Mastery (pet half)
1134964,0,10,,,5,Mastery
1134964,1,8,,,4,Mastery
1134964,2,10,,,5,Mastery
1134966,0,20,,,10,Mastery (pet half)
1134966,1,20,,,10,Mastery (pet half)
1134967,0,12,,,6,Mastery
1134967,1,8,,,4,Mastery
1134968,0,10,,,5,Mastery
1134968,1,-10,,,-5,Mastery
1134969,0,-10,,,-5,Mastery
1134969,2,10,,,5,Mastery
1134970,0,6,,,3,Mastery
1134970,1,10,,,5,Mastery
1134973,0,24,,,12,Mastery
1134974,0,12,,,6,Mastery
1134974,1,12,,,6,Mastery
1134976,0,12,,,6,Mastery
1134976,1,12,,,6,Mastery
1134976,2,12,,,6,Mastery
1134977,0,8,,,4,Mastery
1134977,1,8,,,4,Mastery
1134977,2,8,,,4,Mastery
1134978,0,8,,,4,Mastery
1134978,1,-16,,,-8,Mastery
1134979,0,10,,,5,Mastery
1134981,0,10,,,5,Mastery
1134981,1,-16,,,-8,Mastery
1134982,0,12,,,6,Mastery
1134983,0,10,,,5,Mastery
1134983,1,6,,,3,Mastery
1134985,0,24,,,12,Mastery
1134986,0,12,,,6,Mastery
1134986,1,12,,,6,Mastery
1134987,0,16,,,8,Mastery
1134987,1,10,,,5,Mastery
1134989,0,-6,,,-3,Mastery
1134989,1,24,,,12,Mastery
1134990,0,8,,,4,Mastery
1134990,1,-8,,,-4,Mastery
1134991,0,8,,,4,Mastery
1134991,1,8,,,4,Mastery
1134994,0,12,,,6,Mastery
1134994,1,6,,,3,Mastery
1134996,0,24,,,12,Mastery
1134996,1,-6,,,-3,Mastery
1142858,0,401,74,3.25,321,Scorch
1142859,0,470,86,3.875,376,Scorch
1147814,0,369,69,5.125,295,Searing Pain
1147815,0,429,79,6,343,Searing Pain
1154274,0,-5,,,-10,Whole builds
1154274,1,-5,,,-10,Whole builds
1154276,0,-10,,,-20,Whole builds
1154276,1,-10,,,-20,Whole builds
1154277,0,-15,,,-30,Whole builds
1154277,1,-15,,,-30,Whole builds
1180590,0,15,,,8,Weak pieces
1180660,0,60,,,25,Weak pieces
1180940,1,20,,,10,Weak pieces
1194261,0,16,,,8,Mastery (pet half)
1194261,1,10,,,5,Mastery (pet half)
1195340,0,10,,,-30,Round four
1254274,0,-5,,,-10,Whole builds
1254274,1,-5,,,-10,Whole builds
1254276,0,-10,,,-20,Whole builds
1254276,1,-10,,,-20,Whole builds
1254277,0,-15,,,-30,Whole builds
1254277,1,-15,,,-30,Whole builds
1314164,0,30,,,20,Weak pieces
1314164,1,30,,,20,Weak pieces
1315317,0,15,,,12,Talent
1317792,1,-1000,,,-2000,Bane
1318120,1,12,,,6,Weak pieces
1318829,0,30,,,10,Talent
1319466,0,50,,,30,Weak pieces
1356337,1,15,,,6,Talent
1356337,2,15,,,6,Talent
1556015,0,30,,,15,Extra hit
1567770,0,30,,,15,Extra hit
1567772,0,16,,,8,Extra hit
1569559,0,148,,7.935,230,Frost Bomb
1569566,0,271,,2.226,422,Frost Bomb
1569567,0,347,,2.516,540,Frost Bomb
1569568,0,450,,3,701,Frost Bomb
1569569,0,521,,3.29,812,Frost Bomb
1569570,0,575,,3.677,896,Frost Bomb
1569571,0,665,,4.258,1036,Frost Bomb
1571694,1,30,,,15,Weak pieces
1572216,0,180,,,60,Ambidextrous
1573559,0,25,,,10,Weak pieces
1576263,0,6,,,45,Round four
1576264,0,6,,,50,Round four
1585039,0,150,,,75,Extra hit
1587055,2,20,,,10,Weak pieces
1589063,0,66,,4,33,Devour Mind
1589065,0,118,,2,59,Devour Mind
1589066,0,170,,4,85,Devour Mind
1589067,0,234,,4,117,Devour Mind
1589068,0,306,,4,153,Devour Mind
1589069,0,390,,4,195,Devour Mind
1589070,0,466,,4,233,Devour Mind
1589071,0,490,,4,245,Devour Mind
1589072,0,594,,4,297,Devour Mind
1590237,1,350,,,100,Weak pieces
"""
