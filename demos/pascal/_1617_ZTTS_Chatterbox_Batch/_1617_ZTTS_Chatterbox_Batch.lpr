program _1617_ZTTS_Chatterbox_Batch;
{ _1617_ZTTS_Chatterbox_Batch - zTTS-Chatterbox Batch (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSBatch.Form;
{$R *.res}

var
  ZTTSBatchForm: TZTTSBatchForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Chatterbox Radio - Playlist Queue';
  Application.CreateForm(TZTTSBatchForm, ZTTSBatchForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.