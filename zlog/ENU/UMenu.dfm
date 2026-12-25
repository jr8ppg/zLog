object MenuForm: TMenuForm
  Left = 267
  Top = 64
  BorderStyle = bsDialog
  Caption = 'zLog Menu'
  ClientHeight = 303
  ClientWidth = 562
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  DesignSize = (
    562
    303)
  TextHeight = 13
  object Label1: TMenuForm
    Left = 358
    Top = 287
    Width = 80
    Height = 13
    Alignment = taRightJustify
    Anchors = [akRight, akBottom]
    AutoSize = False
    Caption = 'Callsign'
  end
  object Label3: TLabel
    Left = 308
    Top = 258
    Width = 58
    Height = 13
    Anchors = [akTop, akRight]
    Caption = 'Score coeff.'
    ExplicitLeft = 294
  end
  object OKButton: TButton
    Left = 401
    Top = 270
    Width = 75
    Height = 25
    Anchors = [akRight, akBottom]
    Caption = 'OK'
    Default = True
    TabOrder = 0
    OnClick = OKButtonClick
  end
  object CancelButton: TButton
    Left = 481
    Top = 270
    Width = 75
    Height = 25
    Anchors = [akRight, akBottom]
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 1
  end
  object Button3: TButton
    Left = 172
    Top = 281
    Width = 75
    Height = 25
    Anchors = [akLeft, akBottom]
    Caption = '&Help'
    TabOrder = 2
    Visible = False
    ExplicitTop = 280
  end
  object ContestGroup: TGroupBox
    Left = 8
    Top = 8
    Width = 291
    Height = 287
    Anchors = [akLeft, akTop, akRight, akBottom]
    Caption = 'Contest'
    TabOrder = 3
    DesignSize = (
      291
      287)
    object SelectButton: TSpeedButton
      Tag = 9999
      Left = 183
      Top = 255
      Width = 66
      Height = 23
      Anchors = [akLeft, akBottom]
      Caption = 'Select...'
      Enabled = False
      OnClick = SelectButtonClick
      ExplicitTop = 228
    end
    object rbALLJA: TRadioButton
      Left = 8
      Top = 16
      Width = 105
      Height = 17
      Caption = 'ALL JA'
      Checked = True
      TabOrder = 0
      TabStop = True
      OnClick = SelectContestClick
    end
    object rb6D: TRadioButton
      Tag = 1
      Left = 8
      Top = 32
      Width = 81
      Height = 17
      Caption = '6m && Down '
      TabOrder = 1
      OnClick = SelectContestClick
    end
    object rbFD: TRadioButton
      Tag = 2
      Left = 8
      Top = 48
      Width = 113
      Height = 17
      Caption = 'Field Day'
      TabOrder = 2
      OnClick = SelectContestClick
    end
    object rbACAG: TRadioButton
      Tag = 3
      Left = 8
      Top = 64
      Width = 89
      Height = 17
      Caption = #20840#24066#20840#37089
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnClick = SelectContestClick
    end
    object rbCQWW: TRadioButton
      Tag = 101
      Left = 136
      Top = 16
      Width = 105
      Height = 17
      Caption = 'CQ WW'
      TabOrder = 8
      OnClick = SelectContestClick
    end
    object rbJIDXJA: TRadioButton
      Tag = 103
      Left = 136
      Top = 48
      Width = 57
      Height = 17
      Caption = 'JIDX'
      TabOrder = 10
      OnClick = SelectContestClick
    end
    object rbCQWPX: TRadioButton
      Tag = 102
      Left = 136
      Top = 32
      Width = 65
      Height = 17
      Caption = 'CQ WPX'
      TabOrder = 9
      OnClick = SelectContestClick
    end
    object rbPedi: TRadioButton
      Tag = 200
      Left = 8
      Top = 192
      Width = 73
      Height = 17
      Caption = 'DXpedition'
      TabOrder = 15
      OnClick = SelectContestClick
    end
    object rbJIDXDX: TRadioButton
      Tag = 112
      Left = 8
      Top = 160
      Width = 81
      Height = 17
      Caption = 'JIDX (DX)'
      TabOrder = 11
      Visible = False
      OnClick = SelectContestClick
    end
    object rbGeneral: TRadioButton
      Tag = 959
      Left = 8
      Top = 258
      Width = 169
      Height = 17
      Anchors = [akLeft, akBottom]
      Caption = 'User Defined Contest'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
      Font.Style = []
      ParentFont = False
      TabOrder = 16
      OnClick = SelectContestClick
      OnEnter = rbGeneralEnter
      OnExit = rbGeneralExit
    end
    object rbARRLDX: TRadioButton
      Tag = 107
      Left = 136
      Top = 96
      Width = 113
      Height = 17
      Caption = 'ARRL DX (DX)'
      TabOrder = 14
      OnClick = SelectContestClick
    end
    object rbARRLW: TRadioButton
      Tag = 106
      Left = 136
      Top = 80
      Width = 113
      Height = 17
      Caption = 'ARRL DX (W/VE)'
      TabOrder = 13
      OnClick = SelectContestClick
    end
    object rbAPSprint: TRadioButton
      Tag = 105
      Left = 136
      Top = 64
      Width = 89
      Height = 17
      Caption = 'AP Sprint'
      TabOrder = 12
      OnClick = SelectContestClick
    end
    object rbJA0in: TRadioButton
      Tag = 4
      Left = 8
      Top = 80
      Width = 105
      Height = 17
      Caption = 'ALL JA0 (JA0)'
      TabOrder = 4
      OnClick = SelectContestClick
    end
    object rbJA0out: TRadioButton
      Tag = 5
      Left = 8
      Top = 96
      Width = 105
      Height = 17
      Caption = 'ALL JA0 (others)'
      TabOrder = 5
      OnClick = SelectContestClick
    end
    object rbIARU: TRadioButton
      Tag = 109
      Left = 136
      Top = 128
      Width = 73
      Height = 17
      Caption = 'IARU HF'
      TabOrder = 17
      OnClick = SelectContestClick
    end
    object rbAllAsian: TRadioButton
      Tag = 110
      Left = 136
      Top = 144
      Width = 133
      Height = 17
      Caption = 'All Asian DX (Asia)'
      TabOrder = 18
      OnClick = SelectContestClick
    end
    object rbIOTA: TRadioButton
      Tag = 111
      Left = 136
      Top = 160
      Width = 57
      Height = 17
      Caption = 'IOTA'
      TabOrder = 19
      OnClick = SelectContestClick
    end
    object rbARRL10: TRadioButton
      Tag = 108
      Left = 136
      Top = 112
      Width = 89
      Height = 17
      Caption = 'ARRL 10 m'
      TabOrder = 20
      OnClick = SelectContestClick
      OnExit = rbARRL10Exit
    end
    object rbWAE: TRadioButton
      Tag = 113
      Left = 136
      Top = 176
      Width = 113
      Height = 17
      Caption = 'WAEDC (DX)'
      TabOrder = 21
      OnClick = SelectContestClick
    end
    object rbNYP: TRadioButton
      Tag = 6
      Left = 8
      Top = 112
      Width = 122
      Height = 17
      Caption = 'NEW YEAR PARTY'
      TabOrder = 6
      OnClick = SelectContestClick
    end
    object rbJarlRtty: TRadioButton
      Tag = 114
      Left = 136
      Top = 192
      Width = 141
      Height = 17
      Caption = 'JARL World Wide RTTY'
      TabOrder = 22
      OnClick = SelectContestClick
    end
    object rbBartgRtty: TRadioButton
      Tag = 115
      Left = 136
      Top = 208
      Width = 141
      Height = 17
      Caption = 'BARTG HF RTTY'
      TabOrder = 23
      OnClick = SelectContestClick
    end
    object rbNYP2: TRadioButton
      Tag = 7
      Left = 8
      Top = 128
      Width = 122
      Height = 17
      Caption = 'NYP(rule2)'
      TabOrder = 7
      OnClick = SelectContestClick
    end
  end
  object BandGroup: TRadioButton
    Left = 272
    Top = 8
    Width = 246
    Height = 129
    Caption = 'Band'
    Columns = 2
    ItemIndex = 0
    Items.Strings = (
      'All band'
      '1.9 MHz'
      '3.5 MHz'
      '7 MHz'
      '14 MHz'
      '21 MHz'
      '28 MHz'
      '50 MHz'
      '144 MHz'
      '430 MHz'
      '1200 MHz'
      '2400 MHz'
      '5600 MHz'
      '10GHz && up')
    TabOrder = 4
  end
  object ModeGroup: TRadioGroup
    Left = 457
    Top = 144
    Width = 94
    Height = 128
    Anchors = [akTop, akRight]
    Caption = 'Mode'
    ItemIndex = 0
    Items.Strings = (
      'Ph/CW'
      'CW'
      'Ph'
      'Other'
      'ALL')
    TabOrder = 5
  end
  object editCallsign: TRadioGroup
    Left = 444
    Top = 284
    Width = 65
    Height = 18
    Anchors = [akRight, akBottom]
    AutoSize = False
    CharCase = ecUpperCase
    TabOrder = 6
    ExplicitLeft = 440
    ExplicitTop = 283
  end
  object CheckBox1: TRadioGroup
    Left = 265
    Top = 286
    Width = 87
    Height = 17
    Anchors = [akRight, akBottom]
    Caption = 'Post-contest'
    TabOrder = 7
    ExplicitLeft = 261
    ExplicitTop = 285
  end
  object ScoreCoeffEdit: TEdit
    Left = 371
    Top = 255
    Width = 25
    Height = 18
    Anchors = [akTop, akRight]
    AutoSize = False
    MaxLength = 3
    TabOrder = 8
    Text = '1'
  end
  object GroupBox1: TGroupBox
    Left = 305
    Top = 144
    Width = 146
    Height = 128
    Anchors = [akTop, akRight]
    Caption = 'Category'
    TabOrder = 9
    object Label2: TLabel
      Left = 66
      Top = 100
      Width = 21
      Height = 13
      Caption = 'TX#'
    end
    object radioSingleOp: TRadioButton
      Left = 7
      Top = 19
      Width = 130
      Height = 13
      Caption = 'Single-Op'
      Checked = True
      TabOrder = 0
      TabStop = True
      OnClick = OpGroupClick
    end
    object radioMultiOpMultiTx: TRadioButton
      Tag = 1
      Left = 7
      Top = 38
      Width = 130
      Height = 13
      Caption = 'Multi-Op/Multi-TX'
      TabOrder = 1
      OnClick = OpGroupClick
    end
    object radioMultiOpSingleTx: TRadioButton
      Tag = 2
      Left = 7
      Top = 58
      Width = 130
      Height = 13
      Caption = 'Multi-Op/Single-TX'
      TabOrder = 2
      OnClick = OpGroupClick
    end
    object radioMultiOpTwoTx: TRadioButton
      Tag = 3
      Left = 7
      Top = 78
      Width = 130
      Height = 13
      Caption = 'Multi-Op/Two-TX'
      TabOrder = 3
      OnClick = OpGroupClick
    end
    object comboTxNo: TComboBox
      Left = 92
      Top = 97
      Width = 45
      Height = 21
      Style = csDropDownList
      TabOrder = 4
    end
  end
  object CFGOpenDialog: TOpenDialog
    DefaultExt = 'CFG'
    Filter = 'zLog CFG file|*.cfg'
    Title = 'Open a CFG file'
    Left = 104
  end
end
