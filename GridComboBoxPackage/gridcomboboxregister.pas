unit GridComboBoxRegister;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LResources, Forms, Controls, Graphics, Dialogs,
  GridComboBox; // A leendő komponens unitja

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Custom', [TGridComboBox]);
end;

end.
