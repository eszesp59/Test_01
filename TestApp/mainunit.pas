unit mainunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  GridComboBox; // A komponensünk unitja

type

  { TMainForm }

  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FGridCombo: TGridComboBox;
    FIdLabel: TLabel;
    FJsonLabel: TLabel;
    procedure GridComboChange(Sender: TObject);
  public

  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

{ TMainForm }

procedure TMainForm.FormCreate(Sender: TObject);
const
  SampleJSON =
    '['+
    '{"ID": 1, "Code": "APP", "DeCode": "Apple"},'+
    '{"ID": 2, "Code": "BAN", "DeCode": "Banana"},'+
    '{"ID": 3, "Code": "ORA", "DeCode": "Orange"},'+
    '{"ID": 4, "Code": "STR", "DeCode": "Strawberry"},'+
    '{"ID": 5, "Code": "PEA", "DeCode": "Pear", "Stock": 150}'+
    ']';
begin
  Caption := 'GridComboBox Test';
  Width := 400;
  Height := 300;

  FGridCombo := TGridComboBox.Create(Self);
  FGridCombo.Parent := Self;
  FGridCombo.SetBounds(20, 20, 200, 23);
  FGridCombo.DropDownWidth := 350;
  FGridCombo.OnChange := @GridComboChange;

  FGridCombo.Columns.Add.FieldName := 'Code';
  FGridCombo.Columns.Add.Title := 'Item Code';
  FGridCombo.Columns.Add.Visible := True;

  FGridCombo.Columns.Add.FieldName := 'DeCode';
  FGridCombo.Columns.Add.Title := 'Description';
  FGridCombo.Columns.Add.Visible := True;

  FGridCombo.Columns.Add.FieldName := 'Stock';
  FGridCombo.Columns.Add.Title := 'In Stock';
  FGridCombo.Columns.Add.Visible := True;

  FGridCombo.Columns.Add.FieldName := 'ID';
  FGridCombo.Columns.Add.Visible := False; // ID is not visible in grid

  FGridCombo.LoadFromJSON(SampleJSON);

  // Search in the 'DeCode' column instead of the default 'Code'
  FGridCombo.SearchField := 'DeCode';

  FIdLabel := TLabel.Create(Self);
  FIdLabel.Parent := Self;
  FIdLabel.SetBounds(20, 60, 360, 20);
  FIdLabel.Caption := 'Selected ID: -1';

  FJsonLabel := TLabel.Create(Self);
  FJsonLabel.Parent := Self;
  FJsonLabel.SetBounds(20, 90, 360, 100);
  FJsonLabel.Caption := 'Selected JSON:';
  FJsonLabel.WordWrap := True;

end;

procedure TMainForm.GridComboChange(Sender: TObject);
begin
  FIdLabel.Caption := 'Selected ID: ' + IntToStr(FGridCombo.SelectedID);
  FJsonLabel.Caption := 'Selected JSON: ' + FGridCombo.SelectedRowJSON;
end;

end.
