with Ada.Text_IO;               use Ada.Text_IO;
with Ada.Integer_Text_IO;       use Ada.Integer_Text_IO;
with Ada.Calendar;              use Ada.Calendar;
with Ada.Numerics.Float_Random; use Ada.Numerics.Float_Random;

procedure Laba_Ada is

   protected type Stop_Flag is
      procedure Set_True;
      function Is_Set return Boolean;
   private
      Value : Boolean := False;
   end Stop_Flag;

   protected body Stop_Flag is
      procedure Set_True is
      begin
         Value := True;
      end Set_True;

      function Is_Set return Boolean is
      begin
         return Value;
      end Is_Set;
   end Stop_Flag;

   Thread_Count : Integer;
   Step_Value   : Integer;
   Min_Time     : Integer;
   Max_Time     : Integer;

begin
   Put_Line("Введіть кількість потоків:");
   Get(Thread_Count);
   
   Put_Line("Введіть крок зростання:");
   Get(Step_Value);
   
   Put_Line("Введіть мінімальний час (мс):");
   Get(Min_Time);
   
   Put_Line("Введіть максимальний час (мс):");
   Get(Max_Time);
   
   New_Line;
   Put_Line("--------------------------------------------------");
   Put_Line("Генерую випадковий час та запускаю потоки...");
   Put_Line("--------------------------------------------------");

   declare
      Flags      : array (1 .. Thread_Count) of Stop_Flag;
      Delays     : array (1 .. Thread_Count) of Integer;
      Is_Stopped : array (1 .. Thread_Count) of Boolean := (others => False);
      
      Stopped_Count : Integer := 0;
      Start_Time    : Time;
      Gen           : Generator;

      task type Worker is
         entry Start (ID : Integer; Step : Integer; Index : Integer; Time_Ms : Integer);
      end Worker;

      task body Worker is
         My_ID    : Integer;
         My_Step  : Integer;
         My_Index : Integer;
         My_Time  : Integer;
         Sum      : Long_Long_Integer := 0;
         Elements : Long_Long_Integer := 0;
         Current  : Long_Long_Integer := 0;
      begin
         accept Start (ID : Integer; Step : Integer; Index : Integer; Time_Ms : Integer) do
            My_ID    := ID;
            My_Step  := Step;
            My_Index := Index;
            My_Time  := Time_Ms;
         end Start;

         while not Flags (My_Index).Is_Set loop
            Sum      := Sum + Current;
            Current  := Current + Long_Long_Integer(My_Step);
            Elements := Elements + 1;
         end loop;

         Put_Line ("Потік №" & Integer'Image(My_ID) & 
                   " закінчив за [" & Integer'Image(My_Time) & " мс]" &
                   " | Доданків:" & Long_Long_Integer'Image(Elements) &
                   " | Сума:" & Long_Long_Integer'Image(Sum));
      end Worker;

      Workers : array (1 .. Thread_Count) of Worker;

   begin
      Reset(Gen); 

      for I in 1 .. Thread_Count loop
         Delays(I) := Min_Time + Integer (Float (Max_Time - Min_Time) * Random(Gen));
      end loop;

      Start_Time := Clock;
      for I in 1 .. Thread_Count loop
         Workers(I).Start (ID => I, Step => Step_Value, Index => I, Time_Ms => Delays(I));
      end loop;

      while Stopped_Count < Thread_Count loop
         for I in 1 .. Thread_Count loop
            if not Is_Stopped(I) and then 
               (Clock - Start_Time) >= Duration(Float(Delays(I)) / 1000.0) 
            then
               Flags(I).Set_True;
               Is_Stopped(I) := True;
               Stopped_Count := Stopped_Count + 1;
            end if;
         end loop;
         delay 0.005; 
      end loop;
   end; 
   Put_Line("--------------------------------------------------");
   Put_Line("Всі потоки успішно завершили роботу!");
end Laba_Ada;