{
 "patcher": {
  "fileversion": 1,
  "appversion": {
   "major": 9,
   "minor": 1,
   "revision": 4,
   "architecture": "x64",
   "modernui": 1
  },
  "classnamespace": "box",
  "rect": [
   721.0,
   227.0,
   348.0,
   371.0
  ],
  "openinpresentation": 1,
  "default_fontsize": 10.0,
  "subpatcher_template": "audiostart",
  "boxes": [
   {
    "box": {
     "fontname": "Ableton Sans Light",
     "id": "obj-37",
     "maxclass": "live.dial",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "float"
     ],
     "parameter_enable": 1,
     "patching_rect": [
      668.0,
      -21.0,
      27.0,
      39.0
     ],
     "presentation": 1,
     "presentation_rect": [
      14.0,
      110.0,
      37.0,
      39.0
     ],
     "saved_attribute_attributes": {
      "valueof": {
       "parameter_longname": "Patch",
       "parameter_mmax": 1000.0,
       "parameter_mmin": 1.0,
       "parameter_modmode": 3,
       "parameter_shortname": "Patch",
       "parameter_type": 0,
       "parameter_unitstyle": 1
      }
     },
     "shownumber": 0,
     "varname": "live.dial[2]"
    }
   },
   {
    "box": {
     "id": "obj-36",
     "maxclass": "live.dial",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "float"
     ],
     "parameter_enable": 1,
     "patching_rect": [
      690.22,
      35.0,
      41.0,
      48.0
     ],
     "saved_attribute_attributes": {
      "valueof": {
       "parameter_longname": "live.dial[1]",
       "parameter_modmode": 3,
       "parameter_shortname": "live.dial[1]",
       "parameter_type": 0,
       "parameter_unitstyle": 0
      }
     },
     "varname": "live.dial[1]"
    }
   },
   {
    "box": {
     "id": "obj-33",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      112.0,
      0.0,
      28.0,
      20.0
     ],
     "text": "print"
    }
   },
   {
    "box": {
     "id": "obj-72",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ],
     "patching_rect": [
      365.92591392993927,
      334.0740631222725,
      54.0,
      20.0
     ],
     "text": "route over"
    }
   },
   {
    "box": {
     "id": "obj-71",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      242.02898752689362,
      510.86956948041916,
      50.0,
      20.0
     ],
     "text": "0"
    }
   },
   {
    "box": {
     "id": "obj-68",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      301.4492778778076,
      467.39130824804306,
      50.0,
      20.0
     ],
     "text": "under"
    }
   },
   {
    "box": {
     "id": "obj-66",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      285.92591655254364,
      367.407395362854,
      155.0,
      20.0
     ],
     "text": "if $f1 <= $f2 then under else over"
    }
   },
   {
    "box": {
     "comment": "",
     "id": "obj-6",
     "index": 0,
     "maxclass": "outlet",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      717.0,
      166.3077017068863,
      30.0,
      30.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-3",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "signal",
      "signal"
     ],
     "patching_rect": [
      57.0,
      327.6666764616966,
      41.0,
      20.0
     ],
     "text": "plugin~"
    }
   },
   {
    "box": {
     "id": "obj-103",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      717.0,
      120.0,
      100.0,
      20.0
     ]
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans ExtraLight",
     "id": "obj-94",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      615.043988108635,
      348.6666764616966,
      156.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      232.66714346408844,
      142.0,
      35.0,
      18.0
     ],
     "text": "0.15"
    }
   },
   {
    "box": {
     "id": "obj-89",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      618.0,
      248.099291741848,
      49.0,
      20.0
     ],
     "text": "tosymbol"
    }
   },
   {
    "box": {
     "id": "obj-90",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 4,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "box",
      "rect": [
       134.0,
       167.0,
       824.0,
       620.0
      ],
      "default_fontsize": 10.0,
      "subpatcher_template": "audiostart",
      "boxes": [
       {
        "box": {
         "id": "obj-2",
         "maxclass": "newobj",
         "numinlets": 3,
         "numoutlets": 1,
         "outlettype": [
          "list"
         ],
         "patching_rect": [
          55.5,
          99.0,
          40.0,
          20.0
         ],
         "text": "atoi"
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-1",
         "index": 1,
         "maxclass": "outlet",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          50.0,
          217.0,
          30.0,
          30.0
         ]
        }
       },
       {
        "box": {
         "fontname": "Geneva",
         "fontsize": 10.0,
         "id": "obj-73",
         "maxclass": "newobj",
         "numinlets": 3,
         "numoutlets": 1,
         "outlettype": [
          "int"
         ],
         "patching_rect": [
          50.0,
          160.28368920087814,
          46.0,
          21.0
         ],
         "text": "itoa"
        }
       },
       {
        "box": {
         "fontname": "Geneva",
         "fontsize": 10.0,
         "id": "obj-74",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "outlettype": [
          "",
          ""
         ],
         "patching_rect": [
          50.0,
          129.0780147910118,
          51.0,
          21.0
         ],
         "text": "zl ecils 2"
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-77",
         "index": 1,
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          49.999986282314296,
          40.0,
          30.0,
          30.0
         ]
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "destination": [
          "obj-74",
          0
         ],
         "source": [
          "obj-2",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-1",
          0
         ],
         "source": [
          "obj-73",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-73",
          0
         ],
         "source": [
          "obj-74",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-2",
          0
         ],
         "source": [
          "obj-77",
          0
         ]
        }
       }
      ],
      "bgcolor": [
       1.0,
       1.0,
       1.0,
       1.0
      ]
     },
     "patching_rect": [
      608.0,
      273.099291741848,
      101.0,
      20.0
     ],
     "saved_object_attributes": {
      "fontsize": 10.0,
      "locked_bgcolor": [
       1.0,
       1.0,
       1.0,
       1.0
      ]
     },
     "text": "p removeLast2Chars"
    }
   },
   {
    "box": {
     "id": "obj-91",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      612.0,
      310.099291741848,
      61.0,
      20.0
     ],
     "text": "prepend set"
    }
   },
   {
    "box": {
     "id": "obj-92",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      608.0,
      218.099291741848,
      56.0,
      20.0
     ],
     "text": "round 0.01"
    }
   },
   {
    "box": {
     "id": "obj-88",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      496.66668128967285,
      224.00000667572021,
      49.0,
      20.0
     ],
     "text": "tosymbol"
    }
   },
   {
    "box": {
     "id": "obj-85",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      544.0000162124634,
      500.6666815876961,
      150.0,
      18.0
     ]
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans ExtraLight",
     "id": "obj-83",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      490.66668128967285,
      328.6666764616966,
      157.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      196.42857611179352,
      125.0,
      36.0,
      18.0
     ],
     "text": "0.25"
    }
   },
   {
    "box": {
     "id": "obj-78",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 4,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "box",
      "rect": [
       134.0,
       167.0,
       824.0,
       620.0
      ],
      "default_fontsize": 10.0,
      "subpatcher_template": "audiostart",
      "boxes": [
       {
        "box": {
         "id": "obj-2",
         "maxclass": "newobj",
         "numinlets": 3,
         "numoutlets": 1,
         "outlettype": [
          "list"
         ],
         "patching_rect": [
          55.5,
          99.0,
          40.0,
          20.0
         ],
         "text": "atoi"
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-1",
         "index": 1,
         "maxclass": "outlet",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          50.0,
          217.0,
          30.0,
          30.0
         ]
        }
       },
       {
        "box": {
         "fontname": "Geneva",
         "fontsize": 10.0,
         "id": "obj-73",
         "maxclass": "newobj",
         "numinlets": 3,
         "numoutlets": 1,
         "outlettype": [
          "int"
         ],
         "patching_rect": [
          50.0,
          160.28368920087814,
          46.0,
          21.0
         ],
         "text": "itoa"
        }
       },
       {
        "box": {
         "fontname": "Geneva",
         "fontsize": 10.0,
         "id": "obj-74",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 2,
         "outlettype": [
          "",
          ""
         ],
         "patching_rect": [
          50.0,
          129.0780147910118,
          51.0,
          21.0
         ],
         "text": "zl ecils 2"
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-77",
         "index": 1,
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          49.999986282314296,
          40.0,
          30.0,
          30.0
         ]
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "destination": [
          "obj-74",
          0
         ],
         "source": [
          "obj-2",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-1",
          0
         ],
         "source": [
          "obj-73",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-73",
          0
         ],
         "source": [
          "obj-74",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-2",
          0
         ],
         "source": [
          "obj-77",
          0
         ]
        }
       }
      ],
      "bgcolor": [
       1.0,
       1.0,
       1.0,
       1.0
      ]
     },
     "patching_rect": [
      487.33334785699844,
      248.66667407751083,
      101.0,
      20.0
     ],
     "saved_object_attributes": {
      "fontsize": 10.0,
      "locked_bgcolor": [
       1.0,
       1.0,
       1.0,
       1.0
      ]
     },
     "text": "p removeLast2Chars"
    }
   },
   {
    "box": {
     "id": "obj-52",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      490.66668128967285,
      286.0000085234642,
      61.0,
      20.0
     ],
     "text": "prepend set"
    }
   },
   {
    "box": {
     "id": "obj-50",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      487.33334785699844,
      193.98581606149673,
      56.0,
      20.0
     ],
     "text": "round 0.01"
    }
   },
   {
    "box": {
     "id": "obj-48",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      421.985824406147,
      193.98581606149673,
      45.0,
      20.0
     ],
     "text": "round 0."
    }
   },
   {
    "box": {
     "id": "obj-47",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "patching_rect": [
      424.82270389795303,
      218.099291741848,
      29.5,
      20.0
     ],
     "text": "i"
    }
   },
   {
    "box": {
     "id": "obj-35",
     "maxclass": "newobj",
     "numinlets": 6,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      427.65958338975906,
      133.31915217638016,
      93.0,
      20.0
     ],
     "text": "scale 0. 1. 1. 1000."
    }
   },
   {
    "box": {
     "id": "obj-32",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      427.65958338975906,
      172.0,
      146.0,
      20.0
     ],
     "text": "expr pow(($f1 - 1.) / 10000.\\, 3.)"
    }
   },
   {
    "box": {
     "id": "obj-24",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      406.38298720121384,
      240.08510780334473,
      49.0,
      20.0
     ],
     "text": "tosymbol"
    }
   },
   {
    "box": {
     "id": "obj-17",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      414.1844058036804,
      276.9645411968231,
      61.0,
      20.0
     ],
     "text": "prepend set"
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans ExtraLight",
     "id": "obj-12",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      406.38298720121384,
      328.6666764616966,
      156.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      196.42857611179352,
      106.0,
      36.0,
      18.0
     ],
     "text": "20"
    }
   },
   {
    "box": {
     "id": "obj-95",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      663.22,
      110.0,
      68.0,
      20.0
     ],
     "text": "prepend dial"
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans Light",
     "id": "obj-31",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      103.29670834541321,
      126.37363255023956,
      150.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      154.0,
      125.0,
      45.0,
      18.0
     ],
     "text": "Chaos:"
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans Light",
     "id": "obj-26",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      103.29670834541321,
      127.47253370285034,
      150.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      154.00844767689705,
      106.0,
      52.0,
      18.0
     ],
     "text": "Patches:"
    }
   },
   {
    "box": {
     "fontname": "Ableton Sans Light",
     "id": "obj-25",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      517.0,
      362.0,
      155.0,
      18.0
     ],
     "presentation": 1,
     "presentation_rect": [
      154.0,
      142.0,
      87.0,
      18.0
     ],
     "text": "Category Factor"
    }
   },
   {
    "box": {
     "bgcolor": [
      0.6666666666666666,
      0.6666666666666666,
      0.6666666666666666,
      0.21
     ],
     "fontface": 1,
     "fontname": "Avenir Next",
     "id": "obj-21",
     "maxclass": "textbutton",
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "",
      "",
      "int"
     ],
     "parameter_enable": 0,
     "patching_rect": [
      327.6315758228302,
      -64.25197792053223,
      60.810001373291016,
      21.65997314453125
     ],
     "presentation": 1,
     "presentation_rect": [
      204.0,
      68.0,
      60.810001373291016,
      21.65997314453125
     ],
     "rounded": 21.0,
     "text": "Generate",
     "texton": "Generate",
     "textoncolor": [
      0.9254901960784314,
      0.9254901960784314,
      0.9254901960784314,
      1.0
     ]
    }
   },
   {
    "box": {
     "bgcolor": [
      0.13725490196078433,
      0.1450980392156863,
      0.17254901960784313,
      0.0
     ],
     "drawoffcolor": 1,
     "elementcolor": [
      0.2627450980392157,
      0.596078431372549,
      1.0,
      1.0
     ],
     "floatoutput": 1,
     "id": "obj-20",
     "knobcolor": [
      0.2627450980392157,
      0.596078431372549,
      1.0,
      1.0
     ],
     "knobshape": 6,
     "maxclass": "slider",
     "numinlets": 1,
     "numoutlets": 1,
     "orientation": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "patching_rect": [
      532.0,
      143.31915217638016,
      89.16666454076767,
      10.0
     ],
     "presentation": 1,
     "presentation_rect": [
      61.0,
      145.0,
      89.01099336147308,
      10.0
     ],
     "size": 1.0
    }
   },
   {
    "box": {
     "id": "obj-9",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      572.5,
      104.5625,
      75.0,
      20.0
     ],
     "text": "prepend config"
    }
   },
   {
    "box": {
     "id": "obj-1",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      572.5,
      80.0,
      41.0,
      20.0
     ],
     "text": "pak 10 0.5 0.5"
    }
   },
   {
    "box": {
     "bgcolor": [
      0.7607843137254902,
      0.49411764705882355,
      0.49411764705882355,
      0.0
     ],
     "drawoffcolor": 1,
     "elementcolor": [
      0.18823529411764706,
      0.8784313725490196,
      1.0,
      1.0
     ],
     "floatoutput": 1,
     "id": "obj-106",
     "knobcolor": [
      0.18823529411764706,
      0.8784313725490196,
      1.0,
      1.0
     ],
     "knobshape": 6,
     "maxclass": "slider",
     "numinlets": 1,
     "numoutlets": 1,
     "orientation": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "patching_rect": [
      416.6666567325592,
      51.66666543483734,
      89.16666454076767,
      10.0
     ],
     "presentation": 1,
     "presentation_rect": [
      61.0,
      129.0,
      89.01099336147308,
      10.0
     ],
     "size": 1.0
    }
   },
   {
    "box": {
     "bgcolor": [
      0.13725490196078433,
      0.1450980392156863,
      0.17254901960784313,
      0.0
     ],
     "drawoffcolor": 1,
     "elementcolor": [
      0.4666666666666667,
      0.9803921568627451,
      0.7058823529411765,
      1.0
     ],
     "id": "obj-100",
     "knobcolor": [
      0.4666666666666667,
      0.9803921568627451,
      0.7058823529411765,
      1.0
     ],
     "knobshape": 6,
     "maxclass": "slider",
     "min": 1.0,
     "numinlets": 1,
     "numoutlets": 1,
     "orientation": 1,
     "outlettype": [
      ""
     ],
     "parameter_enable": 0,
     "patching_rect": [
      412.2583307027817,
      16.94413447380066,
      89.38547134399414,
      10.05586552619934
     ],
     "presentation": 1,
     "presentation_rect": [
      61.0,
      110.0,
      89.01099336147308,
      10.0
     ],
     "size": 10000.0
    }
   },
   {
    "box": {
     "id": "obj-19",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      569.0,
      25.0,
      82.0,
      20.0
     ],
     "text": "prepend analyze"
    }
   },
   {
    "box": {
     "id": "obj-14",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      556.1438020467758,
      -7.0,
      49.0,
      20.0
     ],
     "text": "pack s f f"
    }
   },
   {
    "box": {
     "comment": "",
     "id": "obj-22",
     "index": 0,
     "maxclass": "outlet",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      770.5969098806381,
      162.0,
      30.0,
      30.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-27",
     "linecount": 4,
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      744.0,
      15.0,
      239.36170041561127,
      53.0
     ],
     "text": "analyze \"Macintosh HD:/Applications/Ableton Live 12 Suite.app/Contents/App-Resources/Core Library/Samples/One Shots/Drums/Hihat/Hihat Closed 56 TL.wav\" 0. 56.87075"
    }
   },
   {
    "box": {
     "id": "obj-5",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "int",
      "float"
     ],
     "patching_rect": [
      205.0,
      17.0,
      29.5,
      20.0
     ],
     "text": "t 0 f"
    }
   },
   {
    "box": {
     "id": "obj-8",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      175.42309296131134,
      -29.629631996154785,
      154.0,
      20.0
     ],
     "text": "if $f1 < 2000. then $f1 else 2000."
    }
   },
   {
    "box": {
     "id": "obj-7",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 10,
     "outlettype": [
      "float",
      "list",
      "float",
      "float",
      "float",
      "float",
      "float",
      "",
      "int",
      ""
     ],
     "patching_rect": [
      84.93150067329407,
      -64.38355696201324,
      113.5,
      20.0
     ],
     "text": "info~ buffer"
    }
   },
   {
    "box": {
     "id": "obj-43",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "patching_rect": [
      249.31505036354065,
      -91.78081524372101,
      50.0,
      20.0
     ],
     "text": "loadbang"
    }
   },
   {
    "box": {
     "id": "obj-10",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 10,
     "outlettype": [
      "float",
      "list",
      "float",
      "float",
      "float",
      "float",
      "float",
      "",
      "int",
      ""
     ],
     "patching_rect": [
      461.6438020467758,
      -64.38355696201324,
      113.5,
      20.0
     ],
     "text": "info~ buffer"
    }
   },
   {
    "box": {
     "id": "obj-18",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      276.0,
      339.0,
      29.5,
      20.0
     ],
     "text": "stop"
    }
   },
   {
    "box": {
     "id": "obj-13",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0,
     "patching_rect": [
      304.0,
      242.0,
      24.0,
      24.0
     ]
    }
   },
   {
    "box": {
     "clickedimage": 1,
     "id": "obj-2",
     "maxclass": "pictctrl",
     "mode": 1,
     "name": "play 1024.png",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0,
     "parameter_mappable": 0,
     "patching_rect": [
      190.0000028014183,
      95.96795966476202,
      20.0,
      20.0
     ],
     "presentation": 1,
     "presentation_rect": [
      223.70511877536774,
      22.0,
      25.89928150177002,
      26.618705987930298
     ]
    }
   },
   {
    "box": {
     "id": "obj-23",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "signal",
      "signal"
     ],
     "patching_rect": [
      51.0,
      376.0,
      47.0,
      20.0
     ],
     "text": "plugout~"
    }
   },
   {
    "box": {
     "id": "obj-16",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      355.65958338975906,
      105.92592245340347,
      70.0,
      20.0
     ],
     "text": "ignoreclick $1"
    }
   },
   {
    "box": {
     "id": "obj-15",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      341.0,
      55.69444805383682,
      29.5,
      20.0
     ],
     "text": "0"
    }
   },
   {
    "box": {
     "id": "obj-11",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ],
     "patching_rect": [
      182.0,
      149.0,
      40.0,
      20.0
     ],
     "text": "route 1"
    }
   },
   {
    "box": {
     "comment": "",
     "id": "obj-4",
     "index": 0,
     "maxclass": "inlet",
     "numinlets": 0,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      13.04347836971283,
      -27.536232113838196,
      30.0,
      30.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-154",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0,
     "patching_rect": [
      117.0,
      451.0,
      24.0,
      24.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-151",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "patching_rect": [
      126.92309296131134,
      484.0,
      29.5,
      20.0
     ],
     "text": "+"
    }
   },
   {
    "box": {
     "id": "obj-140",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      328.14813739061356,
      400.7407276034355,
      55.0,
      20.0
     ],
     "text": "reset, stop"
    }
   },
   {
    "box": {
     "id": "obj-136",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "float"
     ],
     "patching_rect": [
      157.0,
      428.0,
      40.0,
      20.0
     ],
     "text": "clocker"
    }
   },
   {
    "box": {
     "id": "obj-125",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      113.0,
      519.0,
      40.0,
      20.0
     ],
     "text": "line $1"
    }
   },
   {
    "box": {
     "id": "obj-93",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      "int"
     ],
     "patching_rect": [
      217.5,
      228.0,
      39.0,
      20.0
     ],
     "text": "+ 2000"
    }
   },
   {
    "box": {
     "id": "obj-79",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      217.5,
      192.0,
      66.0,
      20.0
     ],
     "text": "fromsymbol"
    }
   },
   {
    "box": {
     "id": "obj-29",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      217.5,
      159.0,
      132.0,
      20.0
     ],
     "text": "if ($f2 - $f1) > 2000 then $f1"
    }
   },
   {
    "box": {
     "id": "obj-70",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      192.0,
      339.0,
      72.0,
      20.0
     ],
     "text": "prepend start"
    }
   },
   {
    "box": {
     "id": "obj-62",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      104.0,
      181.0,
      44.0,
      20.0
     ],
     "text": "pack f f"
    }
   },
   {
    "box": {
     "id": "obj-61",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      192.0,
      302.0,
      75.0,
      20.0
     ],
     "text": "0. 0."
    }
   },
   {
    "box": {
     "bgcolor": [
      0.25882352941176473,
      0.25882352941176473,
      0.25882352941176473,
      1.0
     ],
     "buffername": "buffer",
     "gridcolor": [
      0.3058823529411765,
      0.34509803921568627,
      0.5725490196078431,
      0.0
     ],
     "id": "obj-55",
     "labels": 0,
     "maxclass": "waveform~",
     "numinlets": 5,
     "numoutlets": 6,
     "outlettype": [
      "float",
      "float",
      "float",
      "float",
      "list",
      ""
     ],
     "patching_rect": [
      13.04347836971283,
      52.17391347885132,
      156.01728619635105,
      67.01710252463818
     ],
     "presentation": 1,
     "presentation_rect": [
      0.0,
      0.0,
      191.2088005542755,
      94.50549912452698
     ],
     "quiet": 1,
     "ruler": 0,
     "selectioncolor": [
      0.6470588235294118,
      0.6470588235294118,
      0.6470588235294118,
      1.0
     ],
     "setmode": 2,
     "vticks": 0,
     "waveformcolor": [
      0.6280259594042201,
      0.9976886297436135,
      0.68436805252518,
      1.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-430",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0,
     "patching_rect": [
      190.0,
      219.0,
      24.0,
      24.0
     ]
    }
   },
   {
    "box": {
     "id": "obj-28",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "signal",
      "bang"
     ],
     "patching_rect": [
      185.18517911434174,
      371.8518396615982,
      65.0,
      20.0
     ],
     "text": "play~ buffer"
    }
   },
   {
    "box": {
     "id": "obj-414",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patcher": {
      "fileversion": 1,
      "appversion": {
       "major": 9,
       "minor": 1,
       "revision": 4,
       "architecture": "x64",
       "modernui": 1
      },
      "classnamespace": "box",
      "rect": [
       478.0,
       176.0,
       1000.0,
       711.0
      ],
      "boxes": [
       {
        "box": {
         "comment": "",
         "id": "obj-6",
         "index": 2,
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          "bang"
         ],
         "patching_rect": [
          93.25,
          39.999990920562766,
          30.0,
          30.0
         ]
        }
       },
       {
        "box": {
         "id": "obj-5",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          46.0,
          85.0,
          29.5,
          22.0
         ],
         "text": "1"
        }
       },
       {
        "box": {
         "id": "obj-4",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          93.5,
          79.0,
          29.5,
          22.0
         ],
         "text": "0"
        }
       },
       {
        "box": {
         "id": "obj-295",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          161.23428118228912,
          293.54503095149994,
          173.0,
          22.0
         ],
         "text": "0.628026 0.997689 0.684368"
        }
       },
       {
        "box": {
         "id": "obj-293",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          306.8728965520859,
          337.2950267791748,
          59.0,
          22.0
         ],
         "text": "0.997689"
        }
       },
       {
        "box": {
         "id": "obj-291",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          340.62289333343506,
          293.54503095149994,
          59.0,
          22.0
         ],
         "text": "0.994975"
        }
       },
       {
        "box": {
         "id": "obj-289",
         "maxclass": "newobj",
         "numinlets": 6,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          173.85822439193726,
          197.3291039466858,
          100.0,
          22.0
         ],
         "text": "scale 0. 1. 0.54 1"
        }
       },
       {
        "box": {
         "id": "obj-288",
         "maxclass": "newobj",
         "numinlets": 6,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          194.02629041671753,
          260.29511523246765,
          100.0,
          22.0
         ],
         "text": "scale 0. 1. 0.54 1"
        }
       },
       {
        "box": {
         "id": "obj-287",
         "maxclass": "newobj",
         "numinlets": 6,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          188.98427391052246,
          238.29511523246765,
          100.0,
          22.0
         ],
         "text": "scale 0. 1. 0.54 1"
        }
       },
       {
        "box": {
         "id": "obj-270",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          304.1103174686432,
          244.22783136367798,
          459.0,
          22.0
         ],
         "text": "expr ((sin((($i1 / 255.0) + ($i2 * 0.125) + 0.6666) * 6.283185) * 127.5) + 127.5 ) / 255."
        }
       },
       {
        "box": {
         "id": "obj-269",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          299.90863704681396,
          208.09337973594666,
          456.0,
          22.0
         ],
         "text": "expr ((sin((($i1 / 255.0) + ($i2 * 0.125) + 0.3333) * 6.283185) * 127.5) + 127.5) / 255."
        }
       },
       {
        "box": {
         "id": "obj-268",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          299.90863704681396,
          182.8832972049713,
          405.0,
          22.0
         ],
         "text": "expr ((sin((($i1 / 255.0) + ($i2 * 0.125)) * 6.283185) * 127.5) + 127.5) / 255."
        }
       },
       {
        "box": {
         "id": "obj-250",
         "maxclass": "newobj",
         "numinlets": 3,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          100.28964734077454,
          260.29511523246765,
          54.0,
          22.0
         ],
         "text": "pack f f f"
        }
       },
       {
        "box": {
         "id": "obj-231",
         "maxclass": "newobj",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          "bang"
         ],
         "patching_rect": [
          93.0,
          113.0,
          56.0,
          22.0
         ],
         "text": "metro 10"
        }
       },
       {
        "box": {
         "id": "obj-227",
         "maxclass": "newobj",
         "numinlets": 5,
         "numoutlets": 4,
         "outlettype": [
          "int",
          "",
          "",
          "int"
         ],
         "patching_rect": [
          93.0,
          137.0,
          82.0,
          22.0
         ],
         "text": "counter 0 255"
        }
       },
       {
        "box": {
         "id": "obj-176",
         "maxclass": "message",
         "numinlets": 2,
         "numoutlets": 1,
         "outlettype": [
          ""
         ],
         "patching_rect": [
          50.0,
          336.29511749744415,
          147.0,
          22.0
         ],
         "text": "waveformcolor $1 $2 $3 1"
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-411",
         "index": 1,
         "maxclass": "inlet",
         "numinlets": 0,
         "numoutlets": 1,
         "outlettype": [
          "bang"
         ],
         "patching_rect": [
          56.0,
          40.0,
          30.0,
          30.0
         ]
        }
       },
       {
        "box": {
         "comment": "",
         "id": "obj-413",
         "index": 1,
         "maxclass": "outlet",
         "numinlets": 1,
         "numoutlets": 0,
         "patching_rect": [
          50.00001033584596,
          417.2950349205628,
          30.0,
          30.0
         ]
        }
       }
      ],
      "lines": [
       {
        "patchline": {
         "destination": [
          "obj-413",
          0
         ],
         "source": [
          "obj-176",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-268",
          0
         ],
         "order": 2,
         "source": [
          "obj-227",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-269",
          0
         ],
         "order": 1,
         "source": [
          "obj-227",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-270",
          0
         ],
         "order": 0,
         "source": [
          "obj-227",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-227",
          0
         ],
         "source": [
          "obj-231",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-176",
          0
         ],
         "order": 1,
         "source": [
          "obj-250",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-295",
          1
         ],
         "order": 0,
         "source": [
          "obj-250",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-289",
          0
         ],
         "source": [
          "obj-268",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-287",
          0
         ],
         "order": 1,
         "source": [
          "obj-269",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-291",
          1
         ],
         "order": 0,
         "source": [
          "obj-269",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-288",
          0
         ],
         "source": [
          "obj-270",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-250",
          1
         ],
         "order": 1,
         "source": [
          "obj-287",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-293",
          1
         ],
         "order": 0,
         "source": [
          "obj-287",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-250",
          2
         ],
         "source": [
          "obj-288",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-250",
          0
         ],
         "source": [
          "obj-289",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-231",
          0
         ],
         "source": [
          "obj-4",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-5",
          0
         ],
         "source": [
          "obj-411",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-231",
          0
         ],
         "source": [
          "obj-5",
          0
         ]
        }
       },
       {
        "patchline": {
         "destination": [
          "obj-4",
          0
         ],
         "source": [
          "obj-6",
          0
         ]
        }
       }
      ]
     },
     "patching_rect": [
      201.5,
      453.0,
      71.0,
      20.0
     ],
     "text": "p changeHue"
    }
   },
   {
    "box": {
     "id": "obj-30",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      13.0,
      19.0,
      54.0,
      20.0
     ],
     "text": "set buffer"
    }
   },
   {
    "box": {
     "id": "obj-900",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "bang",
      "bang"
     ],
     "patching_rect": [
      13.0,
      -2.0,
      35.0,
      22.0
     ],
     "text": "t b b"
    }
   },
   {
    "box": {
     "id": "obj-901",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      300.0,
      -60.0,
      34.0,
      22.0
     ],
     "text": "2082"
    }
   },
   {
    "box": {
     "id": "obj-902",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      345.0,
      -60.0,
      34.0,
      22.0
     ],
     "text": "0.5"
    }
   },
   {
    "box": {
     "id": "obj-903",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      380.0,
      -60.0,
      34.0,
      22.0
     ],
     "text": "0.5"
    }
   },
   {
    "box": {
     "id": "obj-912",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      85.0,
      -2.0,
      55.0,
      22.0
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "obj-910",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "float",
      "float",
      "bang"
     ],
     "patching_rect": [
      175.0,
      -55.0,
      50.0,
      22.0
     ],
     "text": "t f f b"
    }
   },
   {
    "box": {
     "id": "obj-911",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      240.0,
      -30.0,
      29.5,
      22.0
     ],
     "text": "0"
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "destination": [
      "obj-9",
      0
     ],
     "source": [
      "obj-1",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-14",
      0
     ],
     "source": [
      "obj-10",
      9
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-32",
      0
     ],
     "source": [
      "obj-100",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-1",
      1
     ],
     "order": 0,
     "source": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-50",
      0
     ],
     "order": 1,
     "source": [
      "obj-106",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-430",
      0
     ],
     "midpoints": [
      191.5,
      194.10000163316727,
      199.5,
      194.10000163316727
     ],
     "source": [
      "obj-11",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      0
     ],
     "midpoints": [
      122.5,
      545.0,
      101.90430796146393,
      545.0,
      101.90430796146393,
      38.95085743814707,
      22.54347836971283,
      38.95085743814707
     ],
     "source": [
      "obj-125",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-140",
      0
     ],
     "order": 1,
     "source": [
      "obj-13",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-15",
      0
     ],
     "order": 0,
     "source": [
      "obj-13",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-18",
      0
     ],
     "order": 2,
     "source": [
      "obj-13",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-151",
      1
     ],
     "order": 1,
     "source": [
      "obj-136",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-154",
      0
     ],
     "order": 2,
     "source": [
      "obj-136",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-414",
      0
     ],
     "order": 0,
     "source": [
      "obj-136",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-19",
      0
     ],
     "source": [
      "obj-14",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-136",
      0
     ],
     "source": [
      "obj-140",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-16",
      0
     ],
     "midpoints": [
      350.5,
      74.5,
      365.15958338975906,
      74.5
     ],
     "order": 0,
     "source": [
      "obj-15",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-2",
      0
     ],
     "midpoints": [
      350.5,
      84.0603702031076,
      199.5000028014183,
      84.0603702031076
     ],
     "order": 1,
     "source": [
      "obj-15",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-125",
      0
     ],
     "order": 2,
     "source": [
      "obj-151",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-66",
      0
     ],
     "order": 0,
     "source": [
      "obj-151",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-71",
      1
     ],
     "order": 1,
     "source": [
      "obj-151",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-151",
      0
     ],
     "source": [
      "obj-154",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-2",
      0
     ],
     "midpoints": [
      365.15958338975906,
      140.0,
      225.11718890070915,
      140.0,
      225.11718890070915,
      85.96795966476202,
      199.5000028014183,
      85.96795966476202
     ],
     "source": [
      "obj-16",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-12",
      0
     ],
     "source": [
      "obj-17",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-28",
      0
     ],
     "midpoints": [
      285.5,
      365.90000277757645,
      194.68517911434174,
      365.90000277757645
     ],
     "source": [
      "obj-18",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-27",
      1
     ],
     "order": 0,
     "source": [
      "obj-19",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-27",
      0
     ],
     "order": 1,
     "source": [
      "obj-19",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-11",
      0
     ],
     "order": 1,
     "source": [
      "obj-2",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-16",
      0
     ],
     "midpoints": [
      199.5000028014183,
      124.03866733238101,
      365.15958338975906,
      124.03866733238101
     ],
     "order": 0,
     "source": [
      "obj-2",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-92",
      0
     ],
     "source": [
      "obj-20",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-10",
      0
     ],
     "source": [
      "obj-21",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-17",
      0
     ],
     "source": [
      "obj-24",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-6",
      0
     ],
     "source": [
      "obj-27",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-140",
      0
     ],
     "midpoints": [
      240.68517911434174,
      395.90000277757645,
      337.64813739061356,
      395.90000277757645
     ],
     "order": 1,
     "source": [
      "obj-28",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-15",
      0
     ],
     "midpoints": [
      240.68517911434174,
      398.0,
      278.9375,
      398.0,
      278.9375,
      48.710147462785244,
      350.5,
      48.710147462785244
     ],
     "order": 0,
     "source": [
      "obj-28",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-23",
      1
     ],
     "order": 0,
     "source": [
      "obj-28",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-23",
      0
     ],
     "order": 1,
     "source": [
      "obj-28",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-414",
      1
     ],
     "midpoints": [
      240.68517911434174,
      426.40000277757645,
      263.0,
      426.40000277757645
     ],
     "order": 2,
     "source": [
      "obj-28",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-79",
      0
     ],
     "source": [
      "obj-29",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-23",
      1
     ],
     "source": [
      "obj-3",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-23",
      0
     ],
     "source": [
      "obj-3",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      0
     ],
     "source": [
      "obj-30",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-35",
      0
     ],
     "source": [
      "obj-32",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-48",
      0
     ],
     "source": [
      "obj-35",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-95",
      0
     ],
     "source": [
      "obj-37",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      0
     ],
     "midpoints": [
      211.0,
      483.4609375,
      180.32421875,
      483.4609375,
      180.32421875,
      38.82585743814707,
      22.54347836971283,
      38.82585743814707
     ],
     "source": [
      "obj-414",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-15",
      0
     ],
     "order": 0,
     "source": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-7",
      0
     ],
     "order": 2,
     "source": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-136",
      0
     ],
     "order": 2,
     "source": [
      "obj-430",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-414",
      0
     ],
     "midpoints": [
      199.5,
      435.31093913316727,
      211.0,
      435.31093913316727
     ],
     "order": 0,
     "source": [
      "obj-430",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-61",
      0
     ],
     "order": 1,
     "source": [
      "obj-430",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-1",
      0
     ],
     "order": 0,
     "source": [
      "obj-47",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-24",
      0
     ],
     "order": 1,
     "source": [
      "obj-47",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-47",
      0
     ],
     "source": [
      "obj-48",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      2
     ],
     "order": 1,
     "source": [
      "obj-5",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-62",
      1
     ],
     "source": [
      "obj-5",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-62",
      0
     ],
     "order": 0,
     "source": [
      "obj-5",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-88",
      0
     ],
     "source": [
      "obj-50",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-83",
      0
     ],
     "source": [
      "obj-52",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-125",
      0
     ],
     "order": 4,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-13",
      0
     ],
     "order": 1,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-14",
      2
     ],
     "order": 0,
     "source": [
      "obj-55",
      3
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-14",
      1
     ],
     "order": 0,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-15",
      0
     ],
     "order": 2,
     "source": [
      "obj-55",
      3
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-151",
      0
     ],
     "midpoints": [
      77.35039284825325,
      134.12460498139262,
      136.42309296131134,
      134.12460498139262
     ],
     "order": 3,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-29",
      1
     ],
     "midpoints": [
      104.75385008752346,
      127.05819873139262,
      340.0,
      127.05819873139262
     ],
     "order": 3,
     "source": [
      "obj-55",
      3
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-29",
      0
     ],
     "midpoints": [
      77.35039284825325,
      131.90194873139262,
      227.0,
      131.90194873139262
     ],
     "order": 2,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-62",
      1
     ],
     "order": 4,
     "source": [
      "obj-55",
      3
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-62",
      0
     ],
     "order": 5,
     "source": [
      "obj-55",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-66",
      1
     ],
     "order": 1,
     "source": [
      "obj-55",
      3
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-70",
      0
     ],
     "source": [
      "obj-61",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-61",
      1
     ],
     "midpoints": [
      113.5,
      294.3203125,
      257.5,
      294.3203125
     ],
     "source": [
      "obj-62",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-68",
      1
     ],
     "order": 1,
     "source": [
      "obj-66",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-72",
      0
     ],
     "order": 0,
     "source": [
      "obj-66",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-28",
      0
     ],
     "source": [
      "obj-70",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-13",
      0
     ],
     "source": [
      "obj-72",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-52",
      0
     ],
     "source": [
      "obj-78",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-93",
      0
     ],
     "source": [
      "obj-79",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-33",
      0
     ],
     "order": 2,
     "source": [
      "obj-8",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-5",
      0
     ],
     "order": 0,
     "source": [
      "obj-8",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      3
     ],
     "order": 1,
     "source": [
      "obj-8",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-78",
      0
     ],
     "source": [
      "obj-88",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-90",
      0
     ],
     "source": [
      "obj-89",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-6",
      0
     ],
     "source": [
      "obj-9",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-91",
      0
     ],
     "source": [
      "obj-90",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-94",
      0
     ],
     "source": [
      "obj-91",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-1",
      2
     ],
     "order": 1,
     "source": [
      "obj-92",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-89",
      0
     ],
     "order": 0,
     "source": [
      "obj-92",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      3
     ],
     "midpoints": [
      227.0,
      248.27734375,
      173.77210732363164,
      248.27734375,
      173.77210732363164,
      38.95085743814707,
      125.30644301697612,
      38.95085743814707
     ],
     "source": [
      "obj-93",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-22",
      0
     ],
     "source": [
      "obj-95",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-900",
      0
     ],
     "source": [
      "obj-4",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-30",
      0
     ],
     "source": [
      "obj-900",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-901",
      0
     ],
     "source": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-100",
      0
     ],
     "source": [
      "obj-901",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-902",
      0
     ],
     "source": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-106",
      0
     ],
     "source": [
      "obj-902",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-903",
      0
     ],
     "source": [
      "obj-43",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-20",
      0
     ],
     "source": [
      "obj-903",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-912",
      0
     ],
     "source": [
      "obj-900",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-7",
      0
     ],
     "source": [
      "obj-912",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-910",
      0
     ],
     "source": [
      "obj-7",
      6
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-911",
      0
     ],
     "source": [
      "obj-910",
      2
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      0
     ],
     "source": [
      "obj-911",
      0
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-55",
      1
     ],
     "source": [
      "obj-910",
      1
     ]
    }
   },
   {
    "patchline": {
     "destination": [
      "obj-8",
      0
     ],
     "source": [
      "obj-910",
      0
     ]
    }
   }
  ],
  "parameters": {
   "obj-36": [
    "live.dial[1]",
    "live.dial[1]",
    0
   ],
   "obj-37": [
    "Patch",
    "Patch",
    0
   ],
   "parameterbanks": {
    "0": {
     "index": 0,
     "name": "",
     "parameters": [
      "-",
      "-",
      "-",
      "-",
      "-",
      "-",
      "-",
      "-"
     ],
     "buttons": [
      "-",
      "-",
      "-",
      "-",
      "-",
      "-",
      "-",
      "-"
     ]
    }
   },
   "inherited_shortname": 1
  },
  "autosave": 0,
  "bgcolor": [
   0.23921568627450981,
   0.24705882352941178,
   0.27450980392156865,
   1.0
  ],
  "bubble_bgcolor": [
   0.23921568627450981,
   0.24705882352941178,
   0.27450980392156865,
   1.0
  ],
  "oscreceiveudpport": 0
 }
}