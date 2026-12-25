unit UzLogContest;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, StrUtils,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, Menus, ComCtrls, Grids,
  System.Generics.Collections, System.IniFiles,
  UzLogGlobal, UzLogConst, UzLogQSO, UBasicMulti, UBasicScore, UQTCForm,
  UserDefinedContest, UWWZone, UARRLDXMulti;

type
  TWanted = class
    Multi : string;
    Bands : set of TBand;
    constructor Create;
  end;

  TContest = class
  protected
    FNeedCtyDat: Boolean;
    FUseCoeff: Boolean;

    FUseDefaultMessages: Boolean;
    FProv: string;
    FCity: string;
    FCwMessages: array[1..maxbank, 1..maxmessage] of string; //bank 3 is for rtty
    FCwMessageCQ: array[1..3] of string;
    FDefProv: string;
    FDefCity: string;
    FDefCwMessages: array[1..maxbank, 1..maxmessage] of string; //bank 3 is for rtty
    FDefCwMessageCQ: array[1..3] of string;

    function GetUseWARC(): Boolean; virtual;
    function GetIsAvailableBand(b: TBand): Boolean; virtual;
    function GetProv(): string;
    function GetCity(): string;
    function GetCwMessages(Bank: Integer; Index: Integer): string;
    procedure SetCwMessages(Bank: Integer; Index: Integer; v: string);
    function GetCwMessageCQ(Index: Integer): string;
    procedure SetCwMessageCQ(Index: Integer; v: string);
  private
    FContestName : string;
    FContestMode : TContestMode;
    FSerialType: TSerialType;
    FSentStr: string;
    FMultiFound : Boolean; // used in spacebarproc
    FBandLow: TBand;
    FBandHigh: TBand;
    FBandPlan: string;
    FUseWARC: Boolean;

    FUseContestPeriod: Boolean;
    FStartTime: Integer;   // 開始時間 21や0など UTCかどうかはLog.QsoList[0].RSTsentで判断する
    FPeriod: Integer;      // 期間 12,24,48など
    FUseUTC: Boolean;      // False:JST True:UTC
    FSingle10G: Boolean;   // False:10.1Gと10.4Gは別バンド True:10.1Gと10.4Gは１つのバンド
    FAdifContestId: string;

    FColWidths: array[0..16] of Integer;
    FUseNrIme: Boolean;

    // Display exchange on other bands
    FSameExchange: Boolean; // true by default. false when serial number etc

    FMultiForm: TBasicMulti;
    FScoreForm: TBasicScore;
    FZoneForm: TWWZone;
    FStateForm: TARRLDXMulti;
    FWantedList: TList<TWanted>;

    function DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string; virtual;
    function GetUseUTC(): Boolean;
    procedure SetUseUTC(v: Boolean);
    function GetUseContestPeriod(): Boolean;
    function GetColWidths(Index: Integer): Integer;
    procedure SetColWidths(Index: Integer; v: Integer);
    procedure SetContestMode(v: TContestMode);
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); virtual;
    destructor Destroy; override;
    procedure PostWanted(S : string);
    procedure DelWanted(S : string);
    procedure ClearWanted;
    function QTHString(aQSO: TQSO) : string; virtual;
    procedure LogQSO(var aQSO : TQSO; Local : Boolean); virtual;
    procedure ShowScore; virtual;
    procedure ShowMulti; virtual;
    procedure Renew; virtual;
    procedure SetDefaultMessages(); virtual;
    procedure SetDefaultColumnWidths(); virtual;

    function SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string; virtual; {called when space is pressed when Callsign Edit
                                      is in focus AND the callsign is not DUPE}
    procedure SetNrSent(aQSO: TQSO); virtual;
    procedure SetPoints(aQSO: TQSO); virtual; {Sets QSO.points according to band/mode}
                                                {called from ChangeBand/ChangeMode}
    function CheckWinSummary(aQSO : TQSO) : string; virtual; // returns summary for checkcall etc.
    function ADIF_ExchangeRX_FieldName : string; virtual;
    function ADIF_ExchangeRX(aQSO : TQSO) : string; virtual;
    function ADIF_ExtraFieldName : string; virtual;
    function ADIF_ExtraField(aQSO : TQSO) : string; virtual;
    procedure ADIF_Export(FileName : string);
    procedure RenewScoreAndMulti();
    function GetNewMulti1(aQSO : TQSO) : string; virtual;
    function GetNewMulti2(aQSO: TQSO): string; virtual;

    procedure LoadCwMessages();
    procedure SaveCwMessages();
    procedure LoadMyMessagesAll();
    procedure LoadMyMessages(bank: Integer);
    procedure LoadColumnWidths();
    procedure SaveColumnWidths();

    property Name: string read FContestName;
    property Mode: TContestMode read FContestMode write SetContestMode;
    property NeedCtyDat: Boolean read FNeedCtyDat;
    property UseCoeff: Boolean read FUseCoeff;
    property MultiFound: Boolean read FMultiFound write FMultiFound;
    property BandLow: TBand read FBandLow;
    property BandHigh: TBand read FBandHigh;
    property UseWARC: Boolean read GetUseWARC;
    property BandPlan: string read FBandPlan;
    property Single10G: Boolean read FSingle10G write FSingle10G;
    property IsAvailableBand[b: TBand]: Boolean read GetIsAvailableBand;

    property UseContestPeriod: Boolean read GetUseContestPeriod write FUseContestPeriod;
    property StartTime: Integer read FStartTime write FStartTime;
    property Period: Integer read FPeriod write FPeriod;
    property UseUTC: Boolean read GetUseUTC write SetUseUTC;
    property AdifContestId: string read FAdifContestId write FAdifContestId;
    property SerialType: TSerialType read FSerialType write FSerialType;

    property ColWidths[Index: Integer]: Integer read GetColWidths write SetColWidths;
    property UseNrIme: Boolean read FUseNrIme write FUseNrIme;
    property SentStr: string read FSentStr write FSentStr;
    property SameExchange: Boolean read FSameExchange;
    property MultiForm: TBasicMulti read FMultiForm;
    property ScoreForm: TBasicScore read FScoreForm;
    property WantedList: TList<TWanted> read FWantedList;

    property UseDefaultMessages: Boolean read FUseDefaultMessages;
    property Prov: string read GetProv write FProv;
    property City: string read GetCity write FCity;
    property CwMessages[Bank: Integer; Index: Integer]: string read GetCwMessages write SetCwMessages;
    property CwMessageCQ[Index: Integer]: string read GetCwMessageCQ write SetCwMessageCQ;
  end;

  TPedi = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
    function GetNewMulti2(aQSO: TQSO): string; override;
  end;

  TALLJAContest = class(TContest)
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function QTHString(aQSO: TQSO): string; override;
    function CheckWinSummary(aQSO : TQSO) : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TACAGContest = class(TContest)
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
  end;

  TFDContest = class(TContest)
  private
    function DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string; override;
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function QTHString(aQSO: TQSO): string; override;
  end;

  TSixDownContest = class(TContest)
  private
    function DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string; override;
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function QTHString(aQSO: TQSO): string; override;
  end;

  TGeneralContest = class(TContest)
    FConfig: TUserDefinedContest;
    FUserDatLoaded: Boolean;
    function GetUseWARC(): Boolean; override;
    function GetIsAvailableBand(b: TBand): Boolean; override;
  public
    constructor Create(AOwner: TComponent; N, CFGFileName: string; M: TContestMode); reintroduce;
    destructor Destroy(); override;
    procedure SetPoints(aQSO : TQSO); override;
    function GetNewMulti1(aQSO : TQSO) : string; override;
    function GetNewMulti2(aQSO : TQSO) : string; override;

    property Config: TUserDefinedContest read FConfig;
    property UserDatLoaded: Boolean read FUserDatLoaded;
  end;

  TCQWPXContest = class(TContest)
    constructor Create(AOwner: TComponent; N : string; CC: TContestCategory; M: TContestMode); reintroduce;
    function ADIF_ExtraFieldName : string; override;
    function ADIF_ExtraField(aQSO : TQSO) : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TWAEContest = class(TContest)
    QTCForm: TQTCForm;
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    destructor Destroy(); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TIOTAContest = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function QTHString(aQSO: TQSO): string; override;
    function SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
    procedure SetDefaultMessages(); override;
  end;

  TARRL10Contest = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function CheckWinSummary(aQSO : TQSO) : string; override;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TJA0Contest = class(TContest)
    function GetIsAvailableBand(b: TBand): Boolean; override;
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
  end;

  TJA0ContestZero = class(TJA0Contest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
  end;

  TNYP = class(TContest)
  private
    function DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string; override;
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
    function GetNewMulti2(aQSO: TQSO): string; override;
  end;

  TAPSprint = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TCQWWContest = class(TContest)
  public
    constructor Create(AOwner: TComponent; N : string; M: TContestMode; fJIDX: Boolean = False); reintroduce;
    destructor Destroy; override;
    function SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string; override;
    procedure ShowMulti; override;
    function CheckWinSummary(aQSO : TQSO) : string; override;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TIARUContest = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); override;
    function SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string; override;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TJIDXContest = class(TCQWWContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    procedure SetPoints(aQSO : TQSO); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TJIDXContestDX = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    procedure SetPoints(aQSO : TQSO); override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TARRLDXContestDX = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TARRLDXContestW = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TAllAsianContest = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    procedure SetPoints(aQSO : TQSO); override;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
  end;

  TJarlWorldWideRTTY = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    function ADIF_ExchangeRX_FieldName : string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
    function GetNewMulti2(aQSO: TQSO): string; override;
  end;

  TBartgHfRTTY = class(TContest)
    constructor Create(AOwner: TComponent; N : string; M: TContestMode); reintroduce;
    function ADIF_ExtraFieldName() : string; override;
    function ADIF_ExtraField(aQSO: TQSO): string; override;
    function GetNewMulti1(aQSO: TQSO): string; override;
    function GetNewMulti2(aQSO: TQSO): string; override;
  end;

implementation

uses
  UzLogCW, URenewThread,
  UIOTAMulti, UJIDXMulti, UJIDXScore2, UWWMulti, UWWScore,
  UARRLDXScore, UAPSprintScore, UJA0Score, UJA0Multi,
  UARRLWMulti, UAllAsianScore, UJIDX_DX_Multi, UJIDX_DX_Score,
  UWPXMulti, UWPXScore, UWAEMulti, UWAEScore, UIARUMulti, UIARUScore,
  UARRL10Multi, UARRL10Score, UPediScore, UALLJAMulti, UALLJAScore,
  UACAGMulti, UFDMulti, USixDownMulti, UGeneralMulti2, UGeneralScore,
  UJarlWorldWideRTTYScore, UJarlWorldWideRTTYMulti;

constructor TContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   FMultiForm := nil;
   FScoreForm := nil;
   FZoneForm := nil;
   FStateForm := nil;
   FWantedList := TList<TWanted>.Create();

   FSameExchange := True;
   FContestName := N;
   FContestMode := M;

   Log.AcceptDifferentMode := False;
   Log.CountHigherPoints := False;

   Log.QsoList[0].Callsign := dmZlogGlobal.Settings._mycall; // Callsign
   Log.QsoList[0].Memo := N; // Contest name
   Log.QsoList[0].RSTRcvd := 100; // or Field Day coefficient

   FSentStr := '';

   FNeedCtyDat := False;
   FUseCoeff := False;

   FBandLow := b19;
   FBandHigh := b50;
   FUseWARC := False;

   FBandPlan := 'JA';

   FUseContestPeriod := True;
   FStartTime := 21;
   FPeriod := 18;
   UseUTC := False;

   AdifContestId := '';
   FSingle10G := True;

   SetDefaultColumnWidths();
   FUseNrIme := False;

   FUseDefaultMessages := True;
   SetDefaultMessages();

   FDefProv := dmZLogGlobal.Settings._myprov;
   FDefCity := dmZLogGlobal.Settings._mycity;
end;

destructor TContest.Destroy;
begin
   inherited;

   FWantedList.Free();

   if Assigned(FMultiForm) then begin
      FMultiForm.Release();
   end;
   if Assigned(FScoreForm) then begin
      FScoreForm.Release();
   end;
   if Assigned(FZoneForm) then begin
      FZoneForm.Release();
   end;
   if Assigned(FStateForm) then begin
      FStateForm.Release();
   end;
end;

procedure TContest.PostWanted(S: string);
var
   ss, mm: string;
   i, BB: Integer;
   W: TWanted;

begin
   ss := copy(S, 1, 2);
   ss := TrimRight(ss);

   BB := StrToInt(ss);
   if BB <= Ord(HiBand) then begin
      mm := copy(S, 3, 255);
      mm := TrimLeft(mm);
      mm := TrimRight(mm);
      for i := 0 to FWantedList.Count - 1 do begin
         W := FWantedList[i];
         if W.Multi = mm then begin
            W.Bands := W.Bands + [TBand(BB)];
            exit;
         end;
      end;
      W := TWanted.Create;
      W.Multi := mm;
      W.Bands := [TBand(BB)];
      FWantedList.Add(W);
   end;
end;

procedure TContest.DelWanted(S: string);
var
   ss, mm: string;
   i, BB: Integer;
   W: TWanted;
begin
   ss := copy(S, 1, 2);
   ss := TrimRight(ss);

   BB := StrToInt(ss);
   if BB <= Ord(HiBand) then begin
      mm := copy(S, 3, 255);
      mm := TrimLeft(mm);
      mm := TrimRight(mm);
      for i := 0 to FWantedList.Count - 1 do begin
         W := FWantedList[i];
         if W.Multi = mm then begin
            W.Bands := W.Bands - [TBand(BB)];
            if W.Bands = [] then begin
               W.Free;
               FWantedList.Delete(i);
               FWantedList.Pack;
            end;
            exit;
         end;
      end;
   end;
end;

procedure TContest.ClearWanted;
var
   W: TWanted;
   i: Integer;
begin
   for i := 0 to FWantedList.Count - 1 do begin
      W := FWantedList[i];
      W.Free;
   end;

   FWantedList.Clear;
end;

function TContest.QTHString(aQSO: TQSO): string;
begin
   Result := dmZlogGlobal.Settings.CW._city;
end;

procedure TContest.LogQSO(var aQSO: TQSO; Local: Boolean);
begin
   if aQSO.Invalid = False then begin
      if Local = False then
         aQSO.Reserve2 := $AA; // some multi form and editscreen uses this flag

      FMultiForm.AddNoUpdate(aQSO);

      aQSO.Reserve2 := $00;
      FScoreForm.AddNoUpdate(aQSO);
   end;

   aQSO.Reserve := actAdd;
   Log.AddQue(aQSO);
   Log.ProcessQue;

   FMultiForm.UpdateData;
   FScoreForm.UpdateData;
end;

procedure TContest.ShowScore;
begin
   FormShowAndRestore(FScoreForm);
end;

procedure TContest.ShowMulti;
begin
   FormShowAndRestore(FMultiForm);
   if Assigned(FStateForm) then begin
      FormShowAndRestore(FStateForm);
   end;
end;

procedure TContest.Renew;
begin
   if dmZlogGlobal.Settings._renewbythread then begin
      RequestRenewThread;
      exit;
   end;

   RenewScoreAndMulti();

   FMultiForm.UpdateData;
   FScoreForm.UpdateData;
end;

function TContest.SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string;
var
   strNewNumber: string;
begin
   FMultiFound := False;

   if {(strNumber = '') and} (FSameExchange = True) then begin
      strNewNumber := DispExchangeOnOtherBands(strCallsign, b, m);

      if strNewNumber <> '' then begin
         FMultiFound := True;
         strNumber := strNewNumber;
      end;
   end;

   Result := strNumber;
end;

procedure TContest.SetNrSent(aQSO: TQSO);
var
   S: string;
begin
   // セットする値が無いならセットしない
   if (Pos('$Q', FSentStr) > 0) and (QTHString(aQSO) = '') then begin
      Exit;
   end;
   if (Pos('$V', FSentStr) > 0) and (Self.Prov = '') then begin
      Exit;
   end;
   if (Pos('$Z', FSentStr) > 0) and (dmZLogGlobal.Settings._mycqzone = '') then begin
      Exit;
   end;
   if (Pos('$I', FSentStr) > 0) and (dmZLogGlobal.Settings._myiaruzone = '') then begin
      Exit;
   end;
   if (Pos('$P', FSentStr) > 0) and (aQSO.NewPowerStr = '') then begin
      Exit;
   end;
   if (Pos('$A', FSentStr) > 0) and (dmZLogGlobal.Settings._myage = '') then begin
      Exit;
   end;
   if (Pos('$T', FSentStr) > 0) and (dmZLogGlobal.Settings._myiota = '') then begin
      Exit;
   end;
   if (Pos('$H', FSentStr) > 0) then begin
      if ((aQSO.Mode = mCw) or (aQSO.Mode = mRtty)) and (dmZLogGlobal.Settings._myhandle_cw = '') then begin
         Exit;
      end
      else if (dmZLogGlobal.Settings._myhandle_ph = '') then begin
         Exit;
      end;
   end;

   S := SetStrNoAbbrev(FSentStr, aQSO);

   S := StringReplace(S, '_', '', [rfReplaceAll]);

   aQSO.NrSent := S;
end;

procedure TContest.SetPoints(aQSO: TQSO);
begin
end;

function TContest.CheckWinSummary(aQSO: TQSO): string; // returns summary for checkcall etc.
begin
   Result := aQSO.CheckCallSummary;
end;

function TContest.ADIF_ExchangeRX_FieldName: string;
begin
//   if SerialContestType <> 0 then
//      Result := 'srx'
//   else
//      Result := 'srx_string';
   Result := '';
end;

function TContest.ADIF_ExchangeRX(aQSO: TQSO): string;
begin
   Result := aQSO.NrRcvd;
end;

function TContest.ADIF_ExtraFieldName: string;
begin
   Result := '';
end;

function TContest.ADIF_ExtraField(aQSO: TQSO): string;
begin
   Result := '';
end;

procedure TContest.ADIF_Export(filename: string);
var
   f: textfile;
   Header, S, temp: string;
   i: Integer;
   aQSO: TQSO;
   offsetmin: Integer;
   dbl: double;

   function AdifField(F, V: string): string;
   begin
      if F = '' then begin
         Result := '';
      end
      else begin
         Result := '<' + F + ':' + IntToStr(Length(V)) + '>' + V;
      end;
   end;
begin
   Header := 'ADIF export from zLog for Windows'; // +dmZlogGlobal.Settings._mycall;

   AssignFile(f, filename);
   Rewrite(f);

   { str := 'zLog for Windows Text File'; }
   WriteLn(f, Header);
   WriteLn(f, 'All times in UTC');
   WriteLn(f, '<eoh>');

   offsetmin := Log.QsoList[0].RSTsent;
   { if offsetmin = 0 then // default JST for older versions
     offsetmin := -1*9*60; }
   if offsetmin = _USEUTC then // already recorded in utc
      offsetmin := 0;
   dbl := offsetmin / (24 * 60);

   for i := 1 to Log.TotalQSO do begin
      aQSO := Log.QsoList[i];

      S := AdifField('qso_date', FormatDateTime('yyyymmdd', aQSO.Time + dbl));
      S := S + AdifField('time_on', FormatDateTime('hhnn', aQSO.Time + dbl));
      S := S + AdifField('time_off', FormatDateTime('hhnn', aQSO.Time + dbl));

      S := S + AdifField('call', aQSO.Callsign);

      S := S + AdifField('rst_sent', IntToStr(aQSO.RSTsent));

      if FSerialType = stNone then begin
         S := S + AdifField('stx_string', aQSO.NrSent);
      end
      else begin
         S := S + AdifField('stx', IntToStr(aQSO.Serial));
      end;

      S := S + AdifField('rst_rcvd', IntToStr(aQSO.RSTRcvd));

      if FSerialType = stNone then begin
         S := S + AdifField('srx_string', aQSO.NrRcvd);
      end
      else begin
         S := S + AdifField('srx', aQSO.NrRcvd);
      end;

      S := S + AdifField(ADIF_ExchangeRX_FieldName, ADIF_ExchangeRX(aQSO));

      temp := ADIF_ExtraField(aQSO);
      if temp <> '' then begin
         S := S + AdifField(ADIF_ExtraFieldName, temp);
      end;

      S := S + AdifField('band', ADIFBandString[aQSO.Band]);
      S := S + AdifField('mode', ModeString[aQSO.mode]);

      if aQSO.Operator <> '' then begin
         S := S + AdifField('operator', aQSO.Operator);
      end;

      if dmZLogGlobal.Settings.FExportMemoToAdif = True then begin
         if aQSO.Memo <> '' then begin
            S := S + AdifField('comment', aQSO.Memo);
         end;
      end;

      temp := aQSO.FreqStr2;
      if temp <> '' then begin
         S := S + AdifField('freq', temp);
      end;

      temp := AdifContestId;
      if temp <> '' then begin
         S := S + AdifField('contest_id', temp);
      end;

      S := S + '<eor>';

      WriteLn(f, S);
   end;

   CloseFile(f);
end;

procedure TContest.RenewScoreAndMulti();
var
   i: Integer;
   aQSO: TQSO;
begin
   FMultiForm.Reset();
   FScoreForm.Reset();

   // DUPE再計算
   Log.SetDupeFlags;

   FMultiForm.BeginUpdate();

   // Score&NewMulti再計算
   for i := 1 to Log.TotalQSO do begin
      aQSO := Log.QsoList[i];

      if Log.CountHigherPoints = True then begin
         Log.IsDupe(aQSO); // called to set log.differentmodepointer
      end;

      aQSO.Points := 0;
      aQSO.NewMulti1 := False;
      aQSO.NewMulti2 := False;
      aQSO.NewMulti3 := False;

      // 所管外バンドならスキップ
      if (aQSO.Band < FBandLow) or (aQSO.Band > FBandHigh) then begin
         Continue;
      end;

      // WARCバンドチェック
      if (FUseWarc = False) and ((aQSO.Band = b10) or (aQSO.Band = b18) or (aQSO.Band = b24)) then begin
         Continue;
      end;

      if aQSO.Invalid = False then begin
         FMultiForm.AddNoUpdate(aQSO);
         FScoreForm.AddNoUpdate(aQSO);
      end;
   end;

   FMultiForm.EndUpdate();
end;

function TContest.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then begin
      Result := '*';
   end
   else begin
      Result := '';
   end;
end;

function TContest.GetNewMulti2(aQSO: TQSO): string;
begin
   if aQSO.NewMulti2 then begin
      Result := '*';
   end
   else begin
      Result := '';
   end;
end;

function TContest.DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string;
var
   Q: TQSO;
begin
   Q := Log.ObjectOf(strCallsign);
   if Q = nil then begin
      Result := '';
      Exit;
   end;

   Result := Q.NrRcvd;
end;

function TContest.GetUseUTC(): Boolean;
begin
   Result := FUseUTC;   //(Log.QsoList[0].RSTsent = _USEUTC);
end;

procedure TContest.SetUseUTC(v: Boolean);
begin
   FUseUTC := v;

   if FUseUTC then begin
      Log.QsoList[0].RSTsent := _USEUTC;
   end
   else begin
      Log.QsoList[0].RSTsent := UTCOffset();
   end;
end;

function TContest.GetUseContestPeriod(): Boolean;
begin
   if dmZLogGlobal.Settings._use_contest_period = False then begin
      Result := False;
   end
   else begin
      Result := FUseContestPeriod;
   end;
end;

function TContest.GetColWidths(Index: Integer): Integer;
begin
   Result := FColWidths[Index];
end;

procedure TContest.SetColWidths(Index: Integer; v: Integer);
begin
   FColWidths[Index] := v;
end;

procedure TContest.SetContestMode(v: TContestMode);
begin
   FContestMode := v;
   FScoreForm.ContestMode := v;
   FMultiForm.ContestMode := v;
end;

function TContest.GetUseWARC(): Boolean;
begin
   Result := FUseWARC;
end;

function TContest.GetIsAvailableBand(b: TBand): Boolean;
begin
   if b < FBandLow then begin
      Result := False;
      Exit;
   end;

   if b > FBandHigh then begin
      Result := False;
      Exit;
   end;

   if b in [b10, b18, b24] then begin
      Result := FUseWARC;
      Exit;
   end;

   if b = b104g then begin
      Result := Not FSingle10G;
      Exit;
   end;

   Result := True;
end;

procedure TContest.LoadCwMessages();
var
   ini: TIniFile;
   i: Integer;
   SL: TStringList;
   w: Integer;
begin
   ini := TIniFile.Create(ExtractFilePath(Application.ExeName) + 'zlog_cwparams.ini');
   SL := TStringList.Create();
   try
      FUseDefaultMessages := Not ini.SectionExists(FContestName);

      if Self is TPedi then begin
         FSentStr := ini.ReadString(FContestName, 'SentStr', '');
      end;
      FProv := ini.ReadString(FContestName, 'Prov', '');
      FCity := ini.ReadString(FContestName, 'City', '');

      for i := 1 to maxmessage do begin
         FCwMessages[1][i] := ini.ReadString(FContestName, 'A' + IntToStr(i), def_cw_messages[i]);
         FCwMessages[2][i] := ini.ReadString(FContestName, 'B' + IntToStr(i), '');
         FCwMessages[3][i] := ini.ReadString(FContestName, 'R' + IntToStr(i), def_rtty_messages[i]);
      end;
      for i := Low(FCwMessageCQ) to High(FCwMessageCQ) do begin
         FCwMessageCQ[i] := ini.ReadString(FContestName, 'CQ' + IntToStr(i), '');
      end;

      SL.CommaText := ini.ReadString(FContestName, 'ColumnWidths', '');
      if SL.Count = 17 then begin
         for i := 0 to 16 do begin
            w := StrToIntDef(SL[i], 0);
            if w > 0 then begin
               Self.ColWidths[i] := w;
            end;
         end;
      end;

      dmZLogGlobal.Settings.CW._prov := Prov;
      dmZLogGlobal.Settings.CW._city := City;
   finally
      ini.Free();
      SL.Free();
   end;
end;

procedure TContest.SaveCwMessages();
var
   ini: TIniFile;
   i: Integer;
   SL: TStringList;
begin
   ini := TIniFile.Create(ExtractFilePath(Application.ExeName) + 'zlog_cwparams.ini');
   SL := TStringList.Create();
   try
      FProv := dmZLogGlobal.Settings.CW._prov;
      FCity := dmZLogGlobal.Settings.CW._city;

      ini.EraseSection(FContestName);

      if Self is TPedi then begin
         ini.WriteString(FContestName, 'SentStr', FSentStr);
      end;
      ini.WriteString(FContestName, 'Prov', FProv);
      ini.WriteString(FContestName, 'City', FCity);

      for i := 1 to maxmessage do begin
         if FCwMessages[1][i] <> '' then begin
            ini.WriteString(FContestName, 'A' + IntToStr(i), FCwMessages[1][i]);
         end;
      end;
      for i := 1 to maxmessage do begin
         if FCwMessages[2][i] <> '' then begin
            ini.WriteString(FContestName, 'B' + IntToStr(i), FCwMessages[2][i]);
         end;
      end;
      for i := 1 to maxmessage do begin
         if FCwMessages[3][i] <> '' then begin
            ini.WriteString(FContestName, 'R' + IntToStr(i), FCwMessages[3][i]);
         end;
      end;
      for i := Low(FCwMessageCQ) to High(FCwMessageCQ) do begin
         if FCwMessageCQ[i] <> '' then begin
            ini.WriteString(FContestName, 'CQ' + IntToStr(i), FCwMessageCQ[i]);
         end;
      end;

      for i := 0 to 16 do begin
         SL.Add(IntToStr(Self.ColWidths[i]));
      end;
      ini.WriteString(FContestName, 'ColumnWidths', SL.CommaText);
   finally
      ini.Free();
      SL.Free();
   end;
end;

procedure TContest.LoadMyMessagesAll();
begin
   LoadMyMessages(1);
   LoadMyMessages(2);
   LoadMyMessages(3);
   FCwMessageCQ[2] := dmZLogGlobal.Settings.CW.AdditionalCQMessages[2];
   FCwMessageCQ[3] := dmZLogGlobal.Settings.CW.AdditionalCQMessages[3];
   FProv := dmZLogGlobal.Settings._myprov;
   FCity := dmZLogGlobal.Settings._mycity;
end;

procedure TContest.LoadMyMessages(bank: Integer);
var
   i: Integer;
begin
   FUseDefaultMessages := False;
   for i := 1 to 4 do begin
      if dmZLogGlobal.Settings.FImpCwMessage[i] = False then begin
         FCwMessages[bank][i] := dmZLogGlobal.Settings.CW.CWStrBank[bank, i];
      end;
   end;
   for i := 5 to maxmessage do begin
      FCwMessages[bank][i] := dmZLogGlobal.Settings.CW.CWStrBank[bank, i];
   end;
end;

procedure TContest.LoadColumnWidths();
var
   ini: TIniFile;
   i: Integer;
   SL: TStringList;
   S: string;
begin
   ini := TIniFile.Create(ExtractFilePath(Application.ExeName) + 'zlog_cwparams.ini');
   SL := TStringList.Create();
   try
      S := ini.ReadString(FContestName, 'ColumnWidths', '');
      if S = '' then begin
         SetDefaultColumnWidths();
      end
      else begin
         SL.CommaText := S;
         for i := 0 to 16 do begin
            Self.ColWidths[i] := StrToIntDef(SL[i], 1);
         end;
      end;
   finally
      ini.Free();
      SL.Free();
   end;
end;

procedure TContest.SaveColumnWidths();
var
   ini: TIniFile;
   i: Integer;
   SL: TStringList;
begin
   ini := TIniFile.Create(ExtractFilePath(Application.ExeName) + 'zlog_cwparams.ini');
   SL := TStringList.Create();
   try
      for i := 0 to 16 do begin
         SL.Add(IntToStr(Self.ColWidths[i]));
      end;
      ini.WriteString(FContestName, 'ColumnWidths', SL.CommaText);
   finally
      ini.Free();
      SL.Free();
   end;
end;

function TContest.GetProv(): string;
begin
   if FUseDefaultMessages = True then begin
      Result := FDefProv;
   end
   else begin
      Result := FProv;
   end;
end;

function TContest.GetCity(): string;
begin
   if FUseDefaultMessages = True then begin
      Result := FDefCity;
   end
   else begin
      Result := FCity;
   end;
end;

function TContest.GetCwMessages(Bank: Integer; Index: Integer): string;
begin
   if FUseDefaultMessages = True then begin
      Result := FDefCwMessages[Bank, Index];
   end
   else begin
      Result := FCwMessages[Bank, Index];
   end;
end;

procedure TContest.SetCwMessages(Bank: Integer; Index: Integer; v: string);
begin
   FUseDefaultMessages := False;
   FCwMessages[Bank, Index] := v;
end;

function TContest.GetCwMessageCQ(Index: Integer): string;
begin
   if FUseDefaultMessages = True then begin
      Result := FDefCwMessageCQ[Index];
   end
   else begin
      Result := FCwMessageCQ[Index];
   end;
end;

procedure TContest.SetCwMessageCQ(Index: Integer; v: string);
begin
   FCwMessageCQ[Index] := v;
end;

procedure TContest.SetDefaultMessages();
var
   i: Integer;
begin
   for i := 1 to maxmessage do begin
      FCwMessages[1, i] := '';
      FCwMessages[2, i] := '';
      FCwMessages[3, i] := '';
      FDefCwMessages[1, i] := '';
      FDefCwMessages[2, i] := '';
      FDefCwMessages[3, i] := '';
   end;
   for i := Low(FCwMessageCQ) to High(FCwMessageCQ) do begin
      FCwMessageCQ[i] := '';
      FDefCwMessageCQ[i] := '';
   end;

   for i := 1 to 8 do begin
      FDefCwMessages[1, i] := def_cw_messages[i];
      FDefCwMessages[3, i] := def_rtty_messages[i];
   end;
end;

procedure TContest.SetDefaultColumnWidths();
begin
   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

{ TPedi }

constructor TPedi.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TBasicMulti.Create(AOwner);
   FScoreForm := TPediScore.Create(AOwner);

   Log.AcceptDifferentMode := True;

   FSentStr := '';

   FBandLow := b19;
   FBandHigh := HiBand;
   FUseWARC := True;

   FUseContestPeriod := False;
   FStartTime := -1;
   FPeriod := 0;
   FNeedCtyDat := True;

   AdifContestId := '';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 5;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 5;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 3;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TPedi.GetNewMulti1(aQSO: TQSO): string;
begin
   Result := '';
end;

function TPedi.GetNewMulti2(aQSO: TQSO): string;
begin
   Result := '';
end;

{ TALLJAContest }

constructor TALLJAContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TALLJAMulti.Create(AOwner);
   FScoreForm := TALLJAScore.Create(AOwner, b19, b50, M);
   FSentStr := '$V$P';
   FStartTime := 21;
   FPeriod := 24;
   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TALLJAContest.QTHString(aQSO: TQSO): string;
begin
   Result := Self.Prov;
end;

function TALLJAContest.CheckWinSummary(aQSO: TQSO): string;
var
   S: string;
begin
   S := '';
   S := S + FillRight(aQSO.BandStr, 5);
   S := S + aQSO.TimeStr + ' ';
   S := S + FillRight(aQSO.Callsign, 12);
   S := S + FillRight(aQSO.NrRcvd, 5);
   S := S + FillRight(aQSO.ModeStr, 4);
   Result := S;
end;

function TALLJAContest.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then begin
      Result := aQSO.Multi1;
   end
   else begin
      Result := '';
   end;
end;

{ TACAGContest }

constructor TACAGContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TACAGMulti.Create(AOwner);
   FScoreForm := TALLJAScore.Create(AOwner, b19, HiBand, M);
   FSentStr := '$Q$P';
   FBandLow := b19;
   FBandHigh := HiBand;
   FStartTime := 21;
   FPeriod := 24;
   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

{ TFDContest }

constructor TFDContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TFDMulti.Create(AOwner);
   FScoreForm := TALLJAScore.Create(AOwner, b19, HiBand, M);
   FSentStr := '$Q$P';
   FUseCoeff := True;
   FBandLow := b19;
   FBandHigh := HiBand;
   FStartTime := 21;
   FPeriod := 18;
   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TFDContest.QTHString(aQSO: TQSO): string;
begin
   if aQSO.Band <= b1200 then begin
      REsult := Self.Prov;
   end
   else begin
      Result := Self.City;
   end;
end;

function TFDContest.DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string;
var
   j: Integer;
   str: string;
   currshf: Boolean;
   pastQSO, tempQSO: TQSO;
begin
   currshf := IsSHF(aBand);
   pastQSO := nil;
   tempQSO := nil;

   for j := 1 to Log.TotalQSO do begin
      if strCallsign = Log.QsoList[j].Callsign then begin
         if currshf = IsSHF(Log.QsoList[j].Band) then begin
            pastQSO := Log.QsoList[j];
            break;
         end
         else begin
            tempQSO := Log.QsoList[j];
         end;
      end;
   end;

   if pastQSO <> nil then begin
      Result := pastQSO.NrRcvd;
   end
   else begin
      if tempQSO <> nil then begin
         if currshf = True then begin
            if length(tempQSO.NrRcvd) > 3 then
               str := '01' + ExtractPower(tempQSO.NrRcvd)
            else
               str := tempQSO.NrRcvd;

            Result := str;
         end
         else begin
            str := ExtractKenNr(tempQSO.NrRcvd) + ExtractPower(tempQSO.NrRcvd);
            Result := str;
         end;
      end
      else // if tempQSO = nil
      begin
         Result := '';
      end;
   end;
end;

{ TSixDownContest }

constructor TSixDownContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TSixDownMulti.Create(AOwner);
   FScoreForm := TALLJAScore.Create(AOwner, b50, HiBand, M);
   TALLJAScore(FScoreForm).PointTable[b2400] := 2;
   TALLJAScore(FScoreForm).PointTable[b5600] := 2;
   TALLJAScore(FScoreForm).PointTable[b10g] := 2;
   TALLJAScore(FScoreForm).PointTable[b104g] := 0;
   TALLJAScore(FScoreForm).PointTable[b24g] := 2;
   TALLJAScore(FScoreForm).PointTable[b47g] := 2;
   TALLJAScore(FScoreForm).PointTable[b77g] := 2;
   TALLJAScore(FScoreForm).PointTable[b135g] := 2;
   TALLJAScore(FScoreForm).PointTable[b248g] := 2;
   FSentStr := '$Q$P';
   FBandLow := b50;
   FBandHigh := HiBand;
   FStartTime := 21;
   FPeriod := 18;
   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TSixDownContest.QTHString(aQSO: TQSO): string;
begin
   if aQSO.Band <= b1200 then begin
      Result := Self.Prov;
   end
   else begin
      Result := Self.City;
   end;
end;

function TSixDownContest.DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string;
var
   j: Integer;
   str: string;
   currshf: Boolean;
   pastQSO, tempQSO: TQSO;
begin
   currshf := IsSHF(aBand);
   pastQSO := nil;
   tempQSO := nil;

   for j := 1 to Log.TotalQSO do begin
      if strCallsign = Log.QsoList[j].Callsign then begin
         if currshf = IsSHF(Log.QsoList[j].Band) then begin
            pastQSO := Log.QsoList[j];
            break;
         end
         else begin
            tempQSO := Log.QsoList[j];
         end;
      end;
   end;

   if pastQSO <> nil then begin
      Result := pastQSO.NrRcvd;
   end
   else begin
      if tempQSO <> nil then begin
         if currshf = True then begin
            if length(tempQSO.NrRcvd) > 3 then
               str := '01' + ExtractPower(tempQSO.NrRcvd)
            else
               str := tempQSO.NrRcvd;

            Result := str;
         end
         else begin
            str := ExtractKenNr(tempQSO.NrRcvd) + ExtractPower(tempQSO.NrRcvd);
            Result := str;
         end;
      end
      else // if tempQSO = nil
      begin
         Result := '';
      end;
   end;
end;

{ TGeneralContest }

constructor TGeneralContest.Create(AOwner: TComponent; N, CFGFileName: string; M: TContestMode);
var
   i: Integer;
begin
   inherited Create(AOwner, N, M);
   FUserDatLoaded := False;
   FMultiForm := TGeneralMulti2.Create(AOwner);
   FScoreForm := TGeneralScore.Create(AOwner);

   FConfig := TUserDefinedContest.Parse(CFGFileName);
   TGeneralScore(FScoreForm).Config := FConfig;
   TGeneralMulti2(FMultiForm).Config := FConfig;

   if FConfig.DatFileName <> '' then begin
      TGeneralMulti2(FMultiForm).LoadDAT(FConfig.DatFileFullPath);
      if TGeneralMulti2(FMultiForm).MultiList.List.Count > 0 then begin
         FUserDatLoaded := True;
      end;
   end
   else begin
      FUserDatLoaded := True;
   end;

   FSentStr                         := FConfig.Sent;

   Log.AcceptDifferentMode          := FConfig.AcceptDifferentMode;
   Log.AllPhone                     := FConfig.AllPhone;
   Log.CountHigherPoints            := FConfig.CountHigherPoints;
   UseUTC                           := FConfig.UseUTC;

   FSerialType                      := FConfig.SerialContestType;
   FNeedCtyDat                      := FConfig.UseCtyDat;
   FUseCoeff                        := FConfig.Coeff;
   FBandLow                         := FConfig.BandLow;
   FBandHigh                        := FConfig.BandHigh;

   if FConfig.BandPlan <> '' then begin
      FBandPlan := FConfig.BandPlan;
   end;

   FUseContestPeriod                := FConfig.UseContestPeriod;
   FStartTime                       := FConfig.StartTime;
   FPeriod                          := FConfig.Period;

   Log.QsoList[0].Serial := $01; // uses serial number
   FSameExchange                    := FConfig.SameExchange;
   AdifContestId                    := FConfig.ContestId;

   FSingle10G := FConfig.Single10G;

   if SerialType = stNone then begin
      // 送信ＮＲ
      FColWidths[4] := 4;
      FColWidths[5] := 10;
      FColWidths[6] := 4;
      FColWidths[7] := 10;
   end
   else begin
      // 送信ＮＲ
      FColWidths[4] := 4;
      FColWidths[5] := 5;
      FColWidths[6] := 4;
      FColWidths[7] := 5;
   end;

   FUseNrIme := FConfig.UseNrIme;

   FProv := FConfig.Prov;
   FCity := FConfig.City;

   // F1～F4取込
   for i := 1 to 4 do begin
      if dmZLogGlobal.Settings.FImpCwMessage[i] = True then begin
         FDefCwMessages[1, i] := FConfig.CwMessageA[i];
      end;
   end;

   // CQ2,CQ3取り込み
   for i := 2 to 3 do begin
      if dmZLogGlobal.Settings.FImpCQMessage[i] = True then begin
         FDefCwMessageCQ[i] := FConfig.CwMessageCQ[i];
      end;
   end;
end;

destructor TGeneralContest.Destroy();
begin
   Inherited;
   FConfig.Free();
end;

procedure TGeneralContest.SetPoints(aQSO: TQSO);
begin
   TGeneralScore(FScoreForm).CalcPoints(aQSO);
end;

function TGeneralContest.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   temp := '';

   if SerialType = stNone then begin
      if aQSO.NewMulti1 then
         temp := aQSO.Multi1
      else
         temp := '';
   end
   else begin
      if FConfig.PXMulti = 0 then begin
         if aQSO.NewMulti1 then
            temp := aQSO.Multi1;
      end
      else begin
         temp := '  ' + aQSO.Multi1;
         if aQSO.NewMulti1 then
            temp[1] := '*';
      end;
   end;

   Result := temp;
end;

function TGeneralContest.GetNewMulti2(aQSO: TQSO): string;
var
   temp: string;
begin
   if aQSO.NewMulti2 then
      temp := aQSO.Multi2
   else
      temp := '';

   Result := temp;
end;

function TGeneralContest.GetUseWARC(): Boolean;
begin
   Result := FConfig.FUseWarcBand;
end;

function TGeneralContest.GetIsAvailableBand(b: TBand): Boolean;
begin
   if FConfig.PowerTable[b] = '-' then begin
      Result := False;
   end
   else begin
      Result := True;
   end;

   if b = b104g then begin
      Result := Not FConfig.FSingle10G;
      Exit;
   end;
end;

{ TCQWPXContest }

constructor TCQWPXContest.Create(AOwner: TComponent; N: string; CC: TContestCategory; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TWPXMulti.Create(AOwner);
   FScoreForm := TWPXScore.Create(AOwner);
   FZoneForm := nil;
   FStateForm := nil;
   FMultiForm.Reset();

   TWPXScore(FScoreForm).MultiForm := TWPXMulti(FMultiForm);

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSameExchange := False;
   FSentStr := '$S';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   case CC of
      ccSingleOp:          SerialType := stAll;
      ccMultiOpMultiTx:    SerialType := stBand;
      ccMultiOpSingleTx:   SerialType := stMultiSingle;
      ccMultiOpTwoTx:      SerialType := stMultiSingle;
   end;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'CQWPX-CW';
      cmPh: AdifContestId := 'CQWPX-SSB';
      else AdifContestId := 'CQWPX-RTTY';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 5;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 5;      // Rcvd Number
   FColWidths[8] := 6;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 3;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TCQWPXContest.ADIF_ExtraFieldName: string;
begin
   Result := 'pfx';
end;

function TCQWPXContest.ADIF_ExtraField(aQSO: TQSO): string;
begin
   Result := aQSO.Multi1;
end;

function TCQWPXContest.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   temp := '  ' + aQSO.Multi1;

   if aQSO.NewMulti1 then begin
      temp[1] := '*';
   end;

   Result := temp;
end;

constructor TWAEContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TWAEMulti.Create(AOwner);
   FScoreForm := TWAEScore.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;
   QTCForm := TQTCForm.Create(AOwner);

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSameExchange := False;
   FSentStr := '$S';
   FNeedCtyDat := True;

   FBandLow := b35;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'DARC-WAEDC-CW';
      cmPh: AdifContestId := 'DARC-WAEDC-SSB';
      else AdifContestId := 'DARC-WAEDC-RTTY';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

destructor TWAEContest.Destroy();
begin
   Inherited;
   QTCForm.Release();
end;

function TWAEContest.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   temp := '  ' + aQSO.Multi1;

   if aQSO.NewMulti1 then begin
      temp[1] := '*';
   end;

   Result := temp;
end;

{ TIOTAContest }

constructor TIOTAContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;

   FMultiForm := TIOTAMulti.Create(AOwner);
   FScoreForm := TIARUScore.Create(AOwner);
   TIARUScore(FScoreForm).InitGrid(b35, b28);

   UseUTC := True;
   Log.AcceptDifferentMode := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSentStr := '$S$T';
   FNeedCtyDat := True;

   FBandLow := b35;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 12; // UTC
   FPeriod := 24;

   AdifContestId := 'RSGB-IOTA';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 6;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TIOTAContest.QTHString(aQSO: TQSO): string;
begin
   Result := dmZLogGlobal.Settings._myiota;
end;

function TIOTAContest.SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string;
var
   Q: TQSO;
begin
   strNumber := inherited SpaceBarProc(strCallsign, strNumber, b, m);

   Q := TQSO.Create();
   Q.Callsign := strCallsign;
   Q.NrRcvd := strNumber;

   if FMultiFound and (TIOTAMulti(FMultiForm).ExtractMulti(Q) = '') then begin // serial number
      strNumber := '';
   end;

   Result := strNumber;

   Q.Free();
end;

function TIOTAContest.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   // temp := '  '+aQSO.Multi1;
   if aQSO.NewMulti1 then
      temp := aQSO.Multi1;
   Result := temp;
end;

procedure TIOTAContest.SetDefaultMessages();
begin
   Inherited;

   FDefCwMessages[1, 2] := '$C $R$S$T';
   FDefCwMessages[1, 8] := '$R$S$T';
   FDefCwMessages[3, 2] := '$C DE $M $R$S$T $R$S$T BK';
end;

{ TARRL10Contest }

constructor TARRL10Contest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;

   FMultiForm := TARRL10Multi.Create(AOwner);
   FScoreForm := TARRL10Score.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;

   UseUTC := True;
   Log.AcceptDifferentMode := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSameExchange := False;
   FNeedCtyDat := True;

   FBandLow := b28;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   AdifContestId := 'ARRL-10';

   if dmZLogGlobal.IsUSA() then begin
      FSentStr := '$V';
      FColWidths[0] := 3;      // status
      FColWidths[1] := 6;      // date
      FColWidths[2] := 6;      // time
      FColWidths[3] := 12;     // callsign
      FColWidths[4] := 4;      // Sent RST
      FColWidths[5] := 6;      // Sent Number
      FColWidths[6] := 4;      // Rcvd RST
      FColWidths[7] := 6;      // Rcvd Number
      FColWidths[8] := 3;      // multi1
      FColWidths[9] := 3;      // multi2
      FColWidths[10] := 4;     // band
      FColWidths[11] := 4;     // mode
      FColWidths[12] := 6;     // op
      FColWidths[13] := 7;     // memo
      FColWidths[14] := 4;     // point
      FColWidths[15] := 10;    // freq
      FColWidths[16] := 0;     // QSOID
   end
   else begin
      FSentStr := '$S';
      FColWidths[0] := 3;      // status
      FColWidths[1] := 6;      // date
      FColWidths[2] := 6;      // time
      FColWidths[3] := 12;     // callsign
      FColWidths[4] := 4;      // Sent RST
      FColWidths[5] := 6;      // Sent Number
      FColWidths[6] := 4;      // Rcvd RST
      FColWidths[7] := 6;      // Rcvd Number
      FColWidths[8] := 6;      // multi1
      FColWidths[9] := 3;      // multi2
      FColWidths[10] := 4;     // band
      FColWidths[11] := 4;     // mode
      FColWidths[12] := 6;     // op
      FColWidths[13] := 7;     // memo
      FColWidths[14] := 4;     // point
      FColWidths[15] := 10;    // freq
      FColWidths[16] := 0;     // QSOID
   end;
end;

function TARRL10Contest.CheckWinSummary(aQSO: TQSO): string; // returns summary for checkcall etc.
var
   str: string;
begin
   str := aQSO.CheckCallSummary;
   if aQSO.mode = mCW then
      Insert('CW ', str, 5)
   else
      Insert('Ph ', str, 5);

   Result := str;
end;

function TARRL10Contest.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'state';
end;

function TARRL10Contest.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then
      Result := aQSO.Multi1
   else
      Result := '';
end;

{ TJA0Contest }

constructor TJA0Contest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TJA0Multi.Create(AOwner);
   FScoreForm := TJA0Score.Create(AOwner);

   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSameExchange := False;
   FSentStr := '$S';

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'JA';

   FUseContestPeriod := False;
   FStartTime := -1;
   FPeriod := 0;

   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TJA0Contest.GetIsAvailableBand(b: TBand): Boolean;
begin
   Result := Inherited;
   if b = b14 then begin
      Result := False;
   end;
end;

{ TJA0ContestZero }

constructor TJA0ContestZero.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;

   TJA0Multi(FMultiForm).JA0 := True;

   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSameExchange := False;
   FSentStr := '$S';

   AdifContestId := 'JA_DOMESTIC';
end;

{ TNYP }

constructor TNYP.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TBasicMulti.Create(AOwner);
   FScoreForm := TPediScore.Create(AOwner);

   UseUTC := False;
   Log.AcceptDifferentMode := True;

   FSameExchange := True;
   FSentStr := '$H';

   FBandLow := b19;
   FBandHigh := HiBand;
   FBandPlan := 'JA';
   FUseWARC := True;

   FUseContestPeriod := False;
   FStartTime := -1;
   FPeriod := 0;

   AdifContestId := 'JA_DOMESTIC';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
   FUseNrIme := True;
end;

function TNYP.GetNewMulti1(aQSO: TQSO): string;
begin
   Result := '';
end;

function TNYP.GetNewMulti2(aQSO: TQSO): string;
begin
   Result := '';
end;

function TNYP.DispExchangeOnOtherBands(strCallsign: string; aBand: TBand; aMode: TMode): string;
var
   j: Integer;
begin
   for j := 1 to Log.TotalQSO do begin
      if (strCallsign = Log.QsoList[j].Callsign) and (aMode = Log.QsoList[j].Mode)  then begin
         Result := Log.QsoList[j].NrRcvd;
         Exit;
      end;
   end;

   Result := '';
end;

{ TAPSprint }

constructor TAPSprint.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;
   FMultiForm := TWPXMulti.Create(AOwner);
   FScoreForm := TAPSprintScore.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;

   TAPSprintScore(FScoreForm).MultiForm := TWPXMulti(FMultiForm);

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;

   FSameExchange := False;
   FSentStr := '$S';

   FBandLow := b7;
   FBandHigh := b21;
   FBandPlan := 'DX';

   FUseContestPeriod := False;
   FStartTime := -1;
   FPeriod := 0;

   AdifContestId := 'AP-SPRINT';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TAPSprint.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   temp := '  ' + aQSO.Multi1;

   if aQSO.NewMulti1 then begin
      temp[1] := '*';
   end;

   Result := temp;
end;

{ TCQWWContest }

constructor TCQWWContest.Create(AOwner: TComponent; N: string; M: TContestMode; fJIDX: Boolean);
begin
   inherited Create(AOwner, N, M);

   if fJIDX = False then begin
      FMultiForm := TWWMulti.Create(AOwner);
      FScoreForm := TWWScore.Create(AOwner);
      FZoneForm := TWWZone.Create(AOwner);
      TWWMulti(FMultiForm).ZoneForm := FZoneForm;
      if M = cmRtty then begin
         FStateForm := TARRLDXMulti.Create(AOwner);
         FStateForm.Caption := 'State';
         FStateForm.ContestMode := M;
         TWWMulti(FMultiForm).StateForm := FStateForm;
         TWWScore(FScoreForm).UseState := True;
      end;
      FMultiForm.Reset();
   end;

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$Z';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMIx: AdifContestId := '';
      cmCw: AdifContestId := 'CQWW-CW';
      cmPh: AdifContestId := 'CQWW-SSB';
      else AdifContestId := 'CQWW-RTTY';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

destructor TCQWWContest.Destroy;
begin
   TWWMulti(FMultiForm).StateForm := nil;
   inherited;
end;

function TCQWWContest.SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string;
var
   temp: string;
begin
   temp := FMultiForm.GuessZone(strCallsign);
   Result := temp;

   DispExchangeOnOtherBands(strCallsign, b, m);
end;

procedure TCQWWContest.ShowMulti;
begin
   FMultiForm.Show;
   FZoneForm.Show;
   if Assigned(FStateForm) then begin
      FStateForm.Show;
   end;
end;

function TCQWWContest.CheckWinSummary(aQSO: TQSO): string;
var
   S: string;
begin
   S := '';
   S := S + FillRight(aQSO.BandStr, 5);
   S := S + aQSO.TimeStr + ' ';
   S := S + FillRight(aQSO.Callsign, 12);
   S := S + FillRight(aQSO.NrRcvd, 4);
   Result := S;
end;

function TCQWWContest.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'cqz';
end;

function TCQWWContest.GetNewMulti1(aQSO: TQSO): string;
var
   str: string;
begin
   if aQSO.NewMulti1 then
      str := FillRight(aQSO.Multi1, 3)
   else
      str := '   ';
   if aQSO.NewMulti2 then
      str := str + aQSO.Multi2;
   Result := str;
end;

{ TIARUContest }

constructor TIARUContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited;

   FMultiForm := TIARUMulti.Create(AOwner);
   FScoreForm := TIARUScore.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;

   UseUTC := True;
   Log.AcceptDifferentMode := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$I';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 12; // UTC
   FPeriod := 24;

   AdifContestId := 'IARU-HF';

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 4;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TIARUContest.SpaceBarProc(strCallsign: string; strNumber: string; b: TBand; m: TMode): string;
var
   temp: string;
begin
   Result := inherited SpaceBarProc(strCallsign, strNumber, b, m);

   if (FMultiFound = False) and (strNumber = '') then begin
      temp := FMultiForm.GuessZone(strCallsign);
      Result := temp;
   end;
end;

function TIARUContest.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'ituz';
end;

function TIARUContest.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   if aQSO.NewMulti1 then
      temp := aQSO.Multi1
   else
      temp := '';
   Result := temp;
end;

{ TJIDXContest }

constructor TJIDXContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M, True);    //   <-TCQWWContestからの継承なのでinherited不可
   FMultiForm := TJIDXMulti.Create(AOwner);
   FScoreForm := TJIDXScore2.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;
   TJIDXMulti(FMultiForm).ZoneForm := FZoneForm;
   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$V';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 7;  // UTC
   FPeriod := 6;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'JIDX-CW';
      cmPh: AdifContestId := 'JIDX-SSB';
      else AdifContestId := '';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

procedure TJIDXContest.SetPoints(aQSO: TQSO);
begin
   TJIDXScore2(FScoreForm).CalcPoints(aQSO);
end;

function TJIDXContest.GetNewMulti1(aQSO: TQSO): string;
var
   str: string;
begin
   if aQSO.NewMulti1 then
      str := FillRight(aQSO.Multi1, 3)
   else
      str := '   ';
   if aQSO.NewMulti2 then
      str := str + aQSO.Multi2;
   Result := str;
end;

{ TJIDXContestDX }

constructor TJIDXContestDX.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TJIDX_DX_Multi.Create(AOwner);
   FScoreForm := TJIDX_DX_Score.Create(AOwner);
   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$V';
   FNeedCtyDat := True;
   FBandPlan := 'DX';

   FStartTime := 7;  // UTC
   FPeriod := 6;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'JIDX-CW';
      cmPh: AdifContestId := 'JIDX-SSB';
      else AdifContestId := '';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 10;     // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 10;     // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

procedure TJIDXContestDX.SetPoints(aQSO: TQSO);
begin
   TJIDX_DX_Score(FScoreForm).CalcPoints(aQSO);
end;

function TJIDXContestDX.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then begin
      Result := aQSO.Multi1;
   end
   else begin
      Result := '';
   end;
end;

{ TARRLDXContestDX }

constructor TARRLDXContestDX.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);
   FMultiForm := TARRLDXMulti.Create(AOwner);
   FScoreForm := TARRLDXScore.Create(AOwner);

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$N';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'ARRLDX-CW';
      cmPh: AdifContestId := 'ARRLSX-SSB';
      else AdifContestId := '';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TARRLDXContestDX.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'state';
end;

function TARRLDXContestDX.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   if aQSO.NewMulti1 then
      temp := aQSO.Multi1
   else
      temp := '';
   Result := temp;
end;

constructor TARRLDXContestW.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);
   FMultiForm := TARRLWMulti.Create(AOwner);
   TARRLWMulti(FMultiForm).ALLASIANFLAG := False;
   FScoreForm := TARRLDXScore.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$V';
   FNeedCtyDat := True;

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'ARRLDX-CW';
      cmPh: AdifContestId := 'ARRLSX-SSB';
      else AdifContestId := '';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 6;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 6;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TARRLDXContestW.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'rx_pwr';
end;

function TARRLDXContestW.GetNewMulti1(aQSO: TQSO): string;
var
   temp: string;
begin
   if aQSO.NewMulti1 then
      temp := aQSO.Multi1
   else
      temp := '';
   Result := temp;
end;

{ TAllAsianContest }

constructor TAllAsianContest.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TARRLWMulti.Create(AOwner);
   TARRLWMulti(FMultiForm).ALLASIANFLAG := True;
   FScoreForm := TAllAsianScore.Create(AOwner);
   FZoneForm := TWWZone.Create(AOwner);
   FStateForm := nil;

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$A';

   FBandLow := b19;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FNeedCtyDat := True;
   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := '';
      cmCw: AdifContestId := 'ALL-ASIAN-DX-CW';
      cmPh: AdifContestId := 'ALL-ASIAN-DX-SSB';
      else AdifContestId := '';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 5;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 5;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

procedure TAllAsianContest.SetPoints(aQSO: TQSO);
begin
   TAllAsianScore(FScoreForm).CalcPoints(aQSO);
end;

function TAllAsianContest.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'age';
end;

function TAllAsianContest.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then
      Result := aQSO.Multi1
   else
      Result := '';
end;

{ TJarlWorldWideRTTY }

constructor TJarlWorldWideRTTY.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TJarlWorldWideRTTYMulti.Create(AOwner);
   TJarlWorldWideRTTYMulti(FMultiForm).PtSameCont := 2;
   TJarlWorldWideRTTYMulti(FMultiForm).PtDiffCont := 3;
   FScoreForm := TJarlWorldWideRTTYScore.Create(AOwner);

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   FSentStr := '$A';

   FBandLow := b35;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FNeedCtyDat := True;
   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := 'JARL-WW-RTTY';
      cmCw: AdifContestId := 'JARL-WW-RTTY';
      cmPh: AdifContestId := 'JARL-WW-RTTY';
      else AdifContestId := 'JARL-WW-RTTY';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 5;      // Sent Number
   FColWidths[6] := 4;      // Rcvd RST
   FColWidths[7] := 5;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TJarlWorldWideRTTY.ADIF_ExchangeRX_FieldName: string;
begin
   Result := 'age';
end;

function TJarlWorldWideRTTY.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then
      Result := aQSO.Multi1
   else
      Result := '';
end;

function TJarlWorldWideRTTY.GetNewMulti2(aQSO: TQSO): string;
begin
   if aQSO.NewMulti2 then
      Result := aQSO.Multi2
   else
      Result := '';
end;

{ TBartgHfRTTY }

constructor TBartgHfRTTY.Create(AOwner: TComponent; N: string; M: TContestMode);
begin
   inherited Create(AOwner, N, M);

   FMultiForm := TJarlWorldWideRTTYMulti.Create(AOwner, True);
   FMultiForm.Multi2Kind := mkContinent;
   TJarlWorldWideRTTYMulti(FMultiForm).PtSameCont := 1;
   TJarlWorldWideRTTYMulti(FMultiForm).PtDiffCont := 1;
   FScoreForm := TJarlWorldWideRTTYScore.Create(AOwner);
   FScoreForm.UseMulti2 := True;

   UseUTC := True;
   Log.QsoList[0].RSTsent := _USEUTC; // JST = 0; UTC = $FFFF
   Log.QsoList[0].Serial := $01; // uses serial number
   FSerialType := stAll;
   FSentStr := '$S$D';

   FBandLow := b35;
   FBandHigh := b28;
   FBandPlan := 'DX';

   FNeedCtyDat := True;
   FStartTime := 0;  // UTC
   FPeriod := 48;

   case M of
      cmMix: AdifContestId := 'BARTG-RTTY';
      cmCw: AdifContestId := 'BARTG-RTTY';
      cmPh: AdifContestId := 'BARTG-RTTY';
      else AdifContestId := 'BARTG-RTTY';
   end;

   FColWidths[0] := 3;      // status
   FColWidths[1] := 6;      // date
   FColWidths[2] := 6;      // time
   FColWidths[3] := 12;     // callsign
   FColWidths[4] := 4;      // Sent RST
   FColWidths[5] := 8;      // Sent Number
   FColWidths[6] := 8;      // Rcvd RST
   FColWidths[7] := 5;      // Rcvd Number
   FColWidths[8] := 3;      // multi1
   FColWidths[9] := 3;      // multi2
   FColWidths[10] := 4;     // band
   FColWidths[11] := 4;     // mode
   FColWidths[12] := 6;     // op
   FColWidths[13] := 7;     // memo
   FColWidths[14] := 4;     // point
   FColWidths[15] := 10;    // freq
   FColWidths[16] := 0;     // QSOID
end;

function TBartgHfRTTY.ADIF_ExtraFieldName(): string;
begin
   Result := 'CONT';
end;

function TBartgHfRTTY.ADIF_ExtraField(aQSO: TQSO): string;
begin
   Result := aQSO.Continent;
end;

function TBartgHfRTTY.GetNewMulti1(aQSO: TQSO): string;
begin
   if aQSO.NewMulti1 then
      Result := aQSO.Multi1
   else
      Result := '';
end;

function TBartgHfRTTY.GetNewMulti2(aQSO: TQSO): string;
begin
   if aQSO.NewMulti2 then
      Result := aQSO.Multi2
   else
      Result := '';
end;

{ TWanted }

constructor TWanted.Create;
begin
   Multi := '';
   Bands := [];
end;

end.
