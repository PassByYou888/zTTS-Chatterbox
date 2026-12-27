program _1618_ZTTS_Chatterbox_Voices;
{ _1618_ZTTS_Chatterbox_Voices - zTTS-Chatterbox Voices (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSVoices.Form;
{$R *.res}

var
  ZTTSVoicesForm: TZTTSVoicesForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'Chatterbox Radio - Host Audition';
  Application.CreateForm(TZTTSVoicesForm, ZTTSVoicesForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.