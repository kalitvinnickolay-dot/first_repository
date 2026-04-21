use PaidClinic_Kalitvin;
go

-- удаление представления и создание нового из таблиц ПЕРСОНЫ + ПАЦИЕНТЫ

drop view if exists ViewPatients;
go

create or alter view ViewPatients as
select
    Patients.Id
    , Patients.PersonId
    , Persons.Surname      as Patient_Surname
    , Persons.[Name]       as Patient_Name
    , Persons.Patronymic   as Patient_Patronymic
    , Patients.BirthDate   as Patient_BornYear
    , Patients.[Address]   as Patient_Address
from
    Patients join Persons on Patients.PersonId = Persons.Id;
go

-- проверочный запрос
select
    *
from
    ViewPatients;
go


-- удаление представления и создание нового из таблиц ПЕРСОНЫ + ВРАЧИ + СПЕЦИАЛЬНОСТИ

drop view if exists ViewDoctors;
go

create or alter view ViewDoctors as
select
    Doctors.Id                 
    , Persons.Surname          as Doctor_Surname
    , Persons.[Name]           as Doctor_Name
    , Persons.Patronymic       as Doctor_Patronymic
    , Specialties.Specialty    as Doctor_Specialty
    , Doctors.Price            as Doctor_Price
    , Doctors.Interest         as Doctor_Persent
from
    Specialties join (Doctors join Persons on Doctors.PersonId = Persons.Id) on Doctors.SpecialtyId = Specialties.Id;
              
go

-- проверочный запрос
select
    *
from
    ViewDoctors;
go

-- удаление представления и создание нового из таблицы
-- ПРИЕМЫ и двух представлений из предыдущих пунктов или соединения всех таблиц.

drop view if exists ViewAppointments;
go

create or alter view ViewAppointments as
select
    Appointments.Id
    , Appointments.DoctorId
    , Doctor_Surname          
    , Doctor_Name           
    , Doctor_Patronymic      
    , Doctor_Specialty    
    , Doctor_Price
    , Doctor_Persent
    , Appointments.PatientID
    , Patient_Surname      
    , Patient_Name       
    , Patient_Patronymic   
    , Patient_BornYear
    , dateDiff(year, Patient_BornYear, getDate()) as Patient_Age
    , Patient_Address 
    , Appointments.[Date]  as Date_Appointment    
from
    Appointments join ViewPatients on Appointments.PatientID = ViewPatients.Id
                 join ViewDoctors on Appointments.DoctorId = ViewDoctors.Id;
              
go

-- проверочный запрос
select
    *
from
    ViewAppointments;
go

-----------------------------------------------------------------------------------------------

-- 1. Хранимая процедура с параметром.
-- Выбирает информацию о пациентах, фамилия которых начинается с заданной буквы (например, «И»)
create or alter procedure findPatientsBySurnameLetter
    @letter nvarchar (60)
as
begin
    select
	    *
    from
	    ViewPatients
    where
	    Patient_Surname like @letter + '%';
end
go



-- 2. Хранимая процедура с параметром.
-- Выбирает информацию о врачах, имеющих заданную специальность. Например, «хирург»
create or alter procedure findDoctorsBySpecialty
    @specialty nvarchar (50)
as
begin
    select
	    *
    from
	    ViewDoctors
    where
	    Doctor_Specialty = @specialty;
end
go

-- 3. Хранимая процедура без параметров.
-- Выбирает информацию о приемах:
-- фамилия, имя и отчество пациента, дата приема, дата рождения пациента, специальность врача, стоимость приема

create or alter procedure reportByAppointments
as
    select
        Patient_Surname
        ,Patient_Name
        ,Patient_Patronymic
        ,Date_Appointment      
        ,Patient_BornYear
        ,dateDiff(year, Patient_BornYear, getDate()) as Patient_Age
        ,Doctor_Specialty
        ,Doctor_Price   
    from
        ViewAppointments
go

-- 4. Хранимая процедура с параметром.
-- Выбрать информацию о врачах с заданным значением в поле Стоимость приема.

create or alter procedure findAppointmentsByPrice
    @price int
as
begin
    select
        *
    from
        ViewDoctors
    where
        Doctor_Price = @price;
end
go

--5. Хранимая процедура с параметрами.
-- Выбрать информацию о врачах, Процент отчисления на зарплату которых находится в некотором заданном диапазоне.

create or alter procedure findDoctorsByInterest
    @minInterest float,
    @maxInterest float
as
begin
    select 
        *
    from
        ViewDoctors
    where
        Doctor_Persent between @minInterest and @maxInterest;
end
go

-- 6. Запрос к представлению.
-- Вычислить размер заработной платы врача за каждый прием. 
-- Включает поля Фамилия врача, Имя врача, Отчество врача, Специальность врача, Стоимость приема, Зарплата. 
-- Сортировка по полю Фамилия врача

select 
    Doctor_Surname
    ,Doctor_Name
    ,Doctor_Patronymic
    ,Doctor_Specialty
    ,Doctor_Price                                
    ,Doctor_Price * Doctor_Persent / 100 * 0.87 as Doctor_Salary
from
    
    ViewDoctors
order by
    Doctor_Surname;
go

-- 7. Итоговый запрос.
-- Выполнить группировку по полю Дата приема. Для каждой даты вычислить минимальную стоимость приема

select
    Date_Appointment  
    ,count(*)   as Appointments_Amount
    ,min (Doctor_Price)   as MinPrice
from
    ViewAppointments
group by
    Date_Appointment;
go

-- Для тестирования правильности запроса
-- Вывод записей за конкретную дату: дата и стоимость
declare @appointmentDate date = '12-01-2026';

select
    Date_Appointment
    ,Doctor_Price
from
    ViewAppointments
where
    Date_Appointment = @appointmentDate;
go

-- 8. Итоговый запрос с левым соединением.
-- Для ВСЕХ докторов вычисляет количество приемов, сумму оплат за приемы
select
    ViewDoctors.Id
    ,ViewDoctors.Doctor_Surname
    ,ViewDoctors.Doctor_Name
    ,ViewDoctors.Doctor_Patronymic
    ,ViewDoctors.Doctor_Specialty
    ,ViewDoctors.Doctor_Price
    ,count(ViewAppointments.DoctorId) as Appointment_Amount
    ,count(ViewAppointments.DoctorId) * ViewDoctors.Doctor_Price as TotalPrice
from 
    ViewDoctors left join ViewAppointments on ViewDoctors.Id = ViewAppointments.DoctorId 
group by
    ViewDoctors.Id
    ,ViewDoctors.Doctor_Surname
    ,ViewDoctors.Doctor_Name
    ,ViewDoctors.Doctor_Patronymic
    ,ViewDoctors.Doctor_Specialty
    ,ViewDoctors.Doctor_Price;
go

-- 9. Итоговый запрос с левым соединением.
-- Для ВСЕХ пациентов определить количество приемов

select
    ViewPatients.Id
    ,ViewPatients.Patient_Surname
    ,ViewPatients.Patient_Name
    ,ViewPatients.Patient_Patronymic
    ,ViewPatients.Patient_BornYear
    ,dateDiff(year, ViewPatients.Patient_BornYear, getDate()) as Patient_Age
    ,ViewPatients.Patient_Address
    ,count(ViewAppointments.PatientID) as Appointment_Amount
from 
    ViewPatients left join ViewAppointments on ViewPatients.Id = ViewAppointments.PatientID 
group by
    ViewPatients.Id
    ,ViewPatients.Patient_Surname
    ,ViewPatients.Patient_Name
    ,ViewPatients.Patient_Patronymic
    ,ViewPatients.Patient_BornYear
    ,dateDiff(year, ViewPatients.Patient_BornYear, getDate())
    ,ViewPatients.Patient_Address;
go