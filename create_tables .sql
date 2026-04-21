use master;
go

drop database if exists PaidClinic_Kalitvin;
go

-- создание базы данных
create database PaidClinic_Kalitvin;
go

use PaidClinic_Kalitvin;
go
-- создание таблицы ПЕРСОНЫ
create table Persons (
    Id      int identity (1, 1) not null,
    Surname nvarchar (60) not null,
    [Name]  nvarchar (50) not null,
    Patronymic nvarchar (70) not null,
primary key clustered (Id asc)
);
go
-- содание таблицы СПЕЦИАЛЬНОСТИ
create table Specialties (
    Id        int  identity (1, 1) not null,
    Specialty nvarchar (50) not nulL,
primary key clustered (Id asc)
);
go
-- создание таблицы ВРАЧИ с внешними ключами и ограничением 
create table Doctors (
    Id          int   identity (1, 1) not null,
	PersonId    int            not null,
    SpecialtyId int            not null,
	Price       int            not null,
    Interest    float          not null,
primary key clustered (Id asc),
constraint FK_Doctors_Persons        foreign key (PersonId)      references dbo.Persons (Id),
constraint FK_Doctors_Specialties    foreign key (SpecialtyId)   references dbo.Specialties (Id),
constraint CK_Doctors_Price          check (Price > 0), 
);
go
-- создание таблицы ПАЦИЕНТЫ с внешним ключом и ограничением 
create table Patients (
    Id          int   identity (1, 1) not null,
	PersonId    int            not null,
    BirthDate   date           not null,
	[Address]   nvarchar(150)  not null,
primary key clustered (Id asc),
constraint FK_Patients_Persons       foreign key (PersonId)      references dbo.Persons (Id),
constraint CK_Patients_BirthDate     check(BirthDate < getDate()),
);
go
-- создание таблицы ПРИЕМЫ с внешними ключами
create table Appointments (
    Id          int   identity (1, 1) not null,
	[Date]      date           not null,
    DoctorId    int            not null,
	PatientID   int            not null,
primary key clustered (Id asc),
constraint FK_Appointments_Doctors   foreign key (DoctorId)      references dbo.Doctors (Id),
constraint FK_Appointments_Patients  foreign key (PatientID)     references dbo.Patients (Id),
);
go


