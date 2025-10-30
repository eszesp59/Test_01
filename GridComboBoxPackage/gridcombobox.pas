unit GridComboBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, Buttons,
  Db, MemDS, DBGrids, fpjson, jsonparser, LCLType;

type

  { TGridComboBoxColumn }
  TGridComboBoxColumn = class(TCollectionItem)
  private
    FFieldName: string;
    FTitle: string;
    FVisible: Boolean;
  published
    property FieldName: string read FFieldName write FFieldName;
    property Title: string read FTitle write FTitle;
    property Visible: Boolean read FVisible write FVisible default True;
  end;

  { TGridComboBoxColumns }
  TGridComboBoxColumns = class(TCollection)
  private
    function GetItem(Index: Integer): TGridComboBoxColumn;
    procedure SetItem(Index: Integer; const Value: TGridComboBoxColumn);
  public
    constructor Create(AOwner: TPersistent);
    function Add: TGridComboBoxColumn;
    property Items[Index: Integer]: TGridComboBoxColumn read GetItem write SetItem; default;
  end;


  { TGridComboBox }
  TGridComboBox = class(TCustomControl)
  private
    FEdit: TEdit;
    FButton: TSpeedButton;
    FMemDataSet: TMemDataSet;
    FDropDownForm: TForm;
    FDBGrid: TDBGrid;
    FDataSource: TDataSource;

    FColumns: TGridComboBoxColumns;
    FDropDownWidth: Integer;
    FDropDownHeight: Integer;
    FSelectedID: Integer;
    FSelectedRowJSON: String;
    FSearchField: String;
    FSortColumn: String;
    FSortDescending: Boolean;
    FOnChange: TNotifyEvent;
    FOnClick: TNotifyEvent;
    FOnEnter: TNotifyEvent;
    FOnExit: TNotifyEvent;

    procedure SetColumns(const Value: TGridComboBoxColumns);

  protected
    // Belső eseménykezelők
    procedure EditChange(Sender: TObject);
    procedure ButtonClick(Sender: TObject);
    procedure GridDblClick(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DeactivateDropDown(Sender: TObject);
    procedure GridTitleClick(Column: TColumn);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

    procedure ShowDropDown;
    procedure CloseDropDown;
    procedure UpdateSelection;

  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure LoadFromJSON(const AJSON: string);

  published
    property Columns: TGridComboBoxColumns read FColumns write SetColumns;
    property DropDownWidth: Integer read FDropDownWidth write FDropDownWidth default 200;
    property DropDownHeight: Integer read FDropDownHeight write FDropDownHeight default 150;
    property SelectedID: Integer read FSelectedID;
    property SelectedRowJSON: String read FSelectedRowJSON;
    property SearchField: String read FSearchField write FSearchField;

    // Standard properties
    property Align;
    property Anchors;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick: TNotifyEvent read FOnClick write FOnClick;
    property OnEnter: TNotifyEvent read FOnEnter write FOnEnter;
    property OnExit: TNotifyEvent read FOnExit write FOnExit;
  end;

implementation

{ TGridComboBox }

constructor TGridComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csSetCaption, csOpaque];
  Height := 23;
  Width := 150;

  FEdit := TEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.Align := alClient;
  FEdit.OnChange := @EditChange;
  FEdit.OnKeyDown := @EditKeyDown;

  FButton := TSpeedButton.Create(Self);
  FButton.Parent := Self;
  FButton.Width := 21;
  FButton.Align := alRight;
  FButton.Caption := '▼';
  FButton.OnClick := @ButtonClick;

  // Data components
  FMemDataSet := TMemDataSet.Create(Self);
  FDataSource := TDataSource.Create(Self);
  FDataSource.DataSet := FMemDataSet;

  FSelectedID := -1;
  FSelectedRowJSON := '';
  FDropDownWidth := 200;
  FDropDownHeight := 150;
  FSearchField := 'Code'; // Default search field
  FColumns := TGridComboBoxColumns.Create(Self);
  FSortColumn := '';
  FSortDescending := False;
end;

destructor TGridComboBox.Destroy;
begin
  CloseDropDown; // Make sure dropdown form is freed
  FColumns.Free;
  inherited Destroy;
end;

procedure TGridComboBox.SetColumns(const Value: TGridComboBoxColumns);
begin
  FColumns.Assign(Value);
end;

procedure TGridComboBox.LoadFromJSON(const AJSON: string);
var
  JSONData: TJSONData;
  JSONArray: TJSONArray;
  JSONObject: TJSONObject;
  JSONField: TJSONData;
  i, j: Integer;
  FieldName: string;
begin
  if not FMemDataSet.Active then
  begin
    FMemDataSet.Close;
    FMemDataSet.Fields.Clear;
    FMemDataSet.FieldDefs.Clear;
  end;

  try
    JSONData := GetJSON(AJSON);
    if not (JSONData is TJSONArray) then
      raise Exception.Create('Invalid JSON format: Array expected.');

    JSONArray := TJSONArray(JSONData);
    if JSONArray.Count = 0 then
    begin
      FMemDataSet.Open; // Open with empty structure if no data
      Exit;
    end;

    // Create fields from the first object
    JSONObject := TJSONObject(JSONArray.Items[0]);
    for i := 0 to JSONObject.Count - 1 do
    begin
      FieldName := JSONObject.Names[i];
      JSONField := JSONObject.Items[i];
      case JSONField.JSONType of
        jtString: FMemDataSet.FieldDefs.Add(FieldName, ftString, 255);
        jtNumber: FMemDataSet.FieldDefs.Add(FieldName, ftInteger); // Assuming integer for simplicity
        jtBoolean: FMemDataSet.FieldDefs.Add(FieldName, ftBoolean);
      else
        FMemDataSet.FieldDefs.Add(FieldName, ftString, 255); // Default to string
      end;
    end;

    FMemDataSet.Open;

    // Populate data
    for i := 0 to JSONArray.Count - 1 do
    begin
      JSONObject := TJSONObject(JSONArray.Items[i]);
      FMemDataSet.Append;
      for j := 0 to FMemDataSet.FieldDefs.Count - 1 do
      begin
        FieldName := FMemDataSet.FieldDefs[j].Name;
        if JSONObject.Find(FieldName, JSONField) then
        begin
            case FMemDataSet.FieldDefs[j].DataType of
                ftString: FMemDataSet.FieldByName(FieldName).AsString := JSONField.AsString;
                ftInteger: FMemDataSet.FieldByName(FieldName).AsInteger := JSONField.AsInteger;
                ftBoolean: FMemDataSet.FieldByName(FieldName).AsBoolean := JSONField.AsBoolean;
            end;
        end;
      end;
      FMemDataSet.Post;
    end;

  finally
    JSONData.Free;
  end;
end;

// ... a többi metódus implementációja később ...
procedure TGridComboBox.ButtonClick(Sender: TObject);
begin
  if Assigned(FDropDownForm) then
    CloseDropDown
  else
    ShowDropDown;
end;

procedure TGridComboBox.CloseDropDown;
begin
  if Assigned(FDropDownForm) then
  begin
    FDropDownForm.Close;
    FDropDownForm := nil; // The form's OnClose will free it
  end;
end;

procedure TGridComboBox.DeactivateDropDown(Sender: TObject);
begin
  CloseDropDown;
end;

procedure TGridComboBox.EditChange(Sender: TObject);
begin
  if Trim(FEdit.Text) = '' then
  begin
    FMemDataSet.Filtered := False;
    FSelectedID := -1;
    FSelectedRowJSON := '';
    if Assigned(OnChange) then OnChange(Self);
  end
  else
  begin
    FMemDataSet.Filter := FSearchField + ' LIKE ' + QuotedStr(FEdit.Text + '*');
    FMemDataSet.FilterOptions := [foCaseInsensitive];
    FMemDataSet.Filtered := True;
  end;

  // Show dropdown if not already visible and user is typing
  if not Assigned(FDropDownForm) and (Length(FEdit.Text) > 0) then
  begin
    ShowDropDown;
  end;
end;

procedure TGridComboBox.GridDblClick(Sender: TObject);
begin
  UpdateSelection;
end;

procedure TGridComboBox.GridKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0; // Prevent further processing of the key
    UpdateSelection;
  end
  else if Key = VK_ESCAPE then
  begin
    Key := 0; // Prevent further processing of the key
    CloseDropDown;
  end;
end;

procedure TGridComboBox.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DOWN then
  begin
    if not Assigned(FDropDownForm) then ShowDropDown;
    if FMemDataSet.RecordCount > 0 then
    begin
      FDBGrid.SetFocus;
      if FMemDataSet.Eof then FMemDataSet.First else FMemDataSet.Next;
    end;
    Key := 0;
  end
  else if Key = VK_UP then
  begin
    if not Assigned(FDropDownForm) then ShowDropDown;
    if FMemDataSet.RecordCount > 0 then
    begin
      FDBGrid.SetFocus;
      if FMemDataSet.Bof then FMemDataSet.Last else FMemDataSet.Prior;
    end;
    Key := 0;
  end
  else if Key = VK_RETURN then
  begin
    if Assigned(FDropDownForm) and (FMemDataSet.RecordCount > 0) then
    begin
      UpdateSelection;
      Key := 0;
    end;
  end
  else if Key = VK_ESCAPE then
  begin
    if Assigned(FDropDownForm) then
    begin
      CloseDropDown;
      Key := 0;
    end;
  end;
end;

procedure TGridComboBox.GridTitleClick(Column: TColumn);
var
  i, j: integer;
  IndexDef: TIndexDef;
  IndexName: String;
  IsActive: Boolean;
  CurrentColumn: TColumn;
  OriginalTitle: String;
begin
  if FMemDataSet.FieldCount = 0 then Exit;

  if Column.FieldName = FSortColumn then
    FSortDescending := not FSortDescending
  else
  begin
    FSortColumn := Column.FieldName;
    FSortDescending := False;
  end;

  IndexName := 'idx_' + FSortColumn;
  IsActive := FMemDataSet.Active;

  if IsActive then FMemDataSet.Close;

  // Find or create the index
  IndexDef := FMemDataSet.IndexDefs.Find(IndexName);
  if not Assigned(IndexDef) then
  begin
    IndexDef := FMemDataSet.IndexDefs.Add;
    IndexDef.Name := IndexName;
    IndexDef.Fields := FSortColumn;
  end;

  // Set sorting options
  if FSortDescending then
    IndexDef.Options := [ixDescending]
  else
    IndexDef.Options := [];

  FMemDataSet.IndexName := IndexName;

  if IsActive then FMemDataSet.Open;

  // Update column titles with sort markers
  for i := 0 to FDBGrid.Columns.Count - 1 do
  begin
    CurrentColumn := FDBGrid.Columns[i];
    OriginalTitle := '';

    // Find the original title from our Columns definition
    for j := 0 to FColumns.Count - 1 do
    begin
      if FColumns.Items[j].FieldName = CurrentColumn.FieldName then
      begin
        OriginalTitle := FColumns.Items[j].Title;
        break;
      end;
    end;

    // Fallback if not found or empty
    if OriginalTitle = '' then
    begin
        OriginalTitle := CurrentColumn.FieldName;
    end;

    // Set the base title
    CurrentColumn.Title.Caption := OriginalTitle;

    // Add marker to the sorted column
    if CurrentColumn.FieldName = FSortColumn then
    begin
      if FSortDescending then
        CurrentColumn.Title.Caption := OriginalTitle + ' ▼'
      else
        CurrentColumn.Title.Caption := OriginalTitle + ' ▲';
    end;
  end;
end;

procedure TGridComboBox.ShowDropDown;
var
  i: Integer;
  GridColumn: TColumn;
  ScreenPos: TPoint;
begin
  if Assigned(FDropDownForm) or (FMemDataSet.RecordCount = 0) then
    Exit;

  FDropDownForm := TForm.Create(Self);
  FDropDownForm.BorderStyle := bsNone;
  FDropDownForm.FormStyle := fsStayOnTop;
  FDropDownForm.OnDeactivate := @DeactivateDropDown;

  ScreenPos := Parent.ClientToScreen(Point(Left, Top + Height));
  FDropDownForm.SetBounds(ScreenPos.X, ScreenPos.Y, FDropDownWidth, FDropDownHeight);

  FDBGrid := TDBGrid.Create(FDropDownForm);
  FDBGrid.Parent := FDropDownForm;
  FDBGrid.Align := alClient;
  FDBGrid.DataSource := FDataSource;
  FDBGrid.Options := [dgTitles, dgColumnResize, dgRowLines, dgRowSelect, dgAlwaysShowSelection];
  FDBGrid.ReadOnly := True;
  FDBGrid.OnDblClick := @GridDblClick;
  FDBGrid.OnKeyDown := @GridKeyDown;
  FDBGrid.OnTitleClick := @GridTitleClick;

  FDBGrid.Columns.Clear;
  if FColumns.Count > 0 then
  begin
    for i := 0 to FColumns.Count - 1 do
    begin
      if FColumns[i].Visible then
      begin
        GridColumn := FDBGrid.Columns.Add;
        GridColumn.FieldName := FColumns[i].FieldName;
        GridColumn.Title.Caption := FColumns[i].Title;
      end;
    end;
  end
  else
  begin
    // Auto-create columns if none are defined
    for i := 0 to FMemDataSet.FieldDefs.Count - 1 do
    begin
      GridColumn := FDBGrid.Columns.Add;
      GridColumn.FieldName := FMemDataSet.FieldDefs[i].Name;
    end;
  end;

  FDropDownForm.Show;
end;

procedure TGridComboBox.UpdateSelection;
var
  JSONObject: TJSONObject;
  i: Integer;
begin
  if FMemDataSet.IsEmpty then Exit;

  // Update properties
  FSelectedID := FMemDataSet.FieldByName('ID').AsInteger;

  JSONObject := TJSONObject.Create;
  try
    for i := 0 to FMemDataSet.FieldCount - 1 do
    begin
      case FMemDataSet.Fields[i].DataType of
        ftString: JSONObject.Add(FMemDataSet.Fields[i].FieldName, FMemDataSet.Fields[i].AsString);
        ftInteger, ftSmallint, ftWord: JSONObject.Add(FMemDataSet.Fields[i].FieldName, FMemDataSet.Fields[i].AsInteger);
        ftBoolean: JSONObject.Add(FMemDataSet.Fields[i].FieldName, FMemDataSet.Fields[i].AsBoolean);
        // Add other types as needed
      end;
    end;
    FSelectedRowJSON := JSONObject.AsJSON;
  finally
    JSONObject.Free;
  end;

  // Update Edit text
  FEdit.Text := FMemDataSet.FieldByName(FSearchField).AsString;
  FEdit.SelectAll;

  CloseDropDown;

  if Assigned(OnChange) then
    OnChange(Self);
end;

{ TGridComboBoxColumns }

function TGridComboBoxColumns.Add: TGridComboBoxColumn;
begin
  Result := TGridComboBoxColumn(inherited Add);
end;

constructor TGridComboBoxColumns.Create(AOwner: TPersistent);
begin
  inherited Create(TGridComboBoxColumn);
end;

function TGridComboBoxColumns.GetItem(Index: Integer): TGridComboBoxColumn;
begin
  Result := TGridComboBoxColumn(inherited GetItem(Index));
end;

procedure TGridComboBoxColumns.SetItem(Index: Integer;
  const Value: TGridComboBoxColumn);
begin
  inherited SetItem(Index, Value);
end;

end.
