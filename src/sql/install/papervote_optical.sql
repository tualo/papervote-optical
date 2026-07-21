DELIMITER;


CREATE TABLE IF NOT EXISTS `papervote_optical` (
  `pagination_id` bigint(20) NOT NULL,
  `box_id` varchar(32) NOT NULL,
  `stack_id` varchar(32) NOT NULL,
  `ballotpaper_id` int(11) NOT NULL,
  `marks` JSON NOT NULL,
  `edited_marks` JSON DEFAULT '[]',
  `is_final` tinyint default 0,
  `pre_processed` tinyint default 0,
  `login` varchar(255) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  KEY `idx_papervote_optical_pagination_id` (`pagination_id`),
  PRIMARY KEY (`pagination_id`,`box_id`,`stack_id`)
);




alter table papervote_optical modify `marks` JSON NOT NULL;
alter table papervote_optical add if not exists `login` varchar(255) DEFAULT 'NA';
alter table papervote_optical add if not exists `edited_marks` JSON NOT NULL DEFAUlT '[]';
alter table papervote_optical add if not exists `is_final` tinyint default 0;
alter table papervote_optical add if not exists `pre_processed` tinyint default 0;
alter table papervote_optical add if not exists `is_visible_ok` tinyint default 0;

DELIMITER //

CREATE OR REPLACE TRIGGER `papervote_optical_bu_defaults` BEFORE
UPDATE ON `papervote_optical` FOR EACH ROW BEGIN
set new.login = getSessionUser();
END //

CREATE OR REPLACE TRIGGER `papervote_optical_bu_defaults` BEFORE
UPDATE ON `papervote_optical` FOR EACH ROW BEGIN
  if  not(OLD.is_visible_ok=0 and NEW.is_visible_ok=1) then
      set new.login = getSessionUser();
  end if;
END //


CREATE OR REPLACE TRIGGER `papervote_optical_bi_defaults` BEFORE
INSERT ON `papervote_optical` FOR EACH ROW BEGIN
set new.login = getSessionUser();
END // 



CREATE OR REPLACE TRIGGER `papervote_optical_bi_check_consistency` BEFORE
INSERT ON `papervote_optical` FOR EACH ROW BEGIN

  IF (substring(new.stack_id,1,3) <> 'FC3') THEN
    signal sqlstate '45000' set message_text = 'Der Stapelcode ist ungueltig. Er muss mit FC3 beginnen.';
  END IF;

  IF (substring(new.box_id,1,3) = 'FC8') THEN

      IF EXISTS(select 1 from stapel2 where id = new.stack_id ) then
          signal sqlstate '45000' set message_text = 'Der Stapelcode existiert bereits in der Zweitzaehlung. Bitte ueberpruefen Sie den Stapelcode.';
      END IF;
      IF EXISTS(select 1 from stimmzettel2 where id = new.pagination_id ) then
          signal sqlstate '45000' set message_text = 'Der Paginierung existiert bereits in der Zweitzaehlung.';
      END IF;
      IF EXISTS(select 1 from stimmzettel1 where id = new.pagination_id and abgebrochen=0) then
         
          set @box_id = (select kisten1 from stapel1 where id in (select stapel1 from stimmzettel1 where id = new.pagination_id) );
          set @stack_id = (select stapel1 from stimmzettel1 where id = new.pagination_id);
          if @stack_id <> new.stack_id then
            set @msg = concat( 'Die Paginierung existiert bereits in der Erstzaehlung. (Stapel: ' , ifnull(@stack_id,'-') + ', Kiste: ' , ifnull(@box_id,'-') , ').');
            signal sqlstate '45000' set message_text = @msg;
        END IF;
      END IF;


  ELSEIF (substring(new.box_id,1,3) = 'FC4') THEN
      
      IF NOT EXISTS(select 1 from stapel1 where id = new.stack_id ) then
          signal sqlstate '45000' set message_text = 'Der Stapelcode existiert nicht in der Erstzaehlung. Bitte ueberpruefen Sie den Stapelcode.';
      END IF;

      IF NOT EXISTS(select 1 from stimmzettel1 where id = new.pagination_id and stapel1 = new.stack_id ) then
          signal sqlstate '45000' set message_text = 'Die Paginierung wurde nicht in der Erstzaehlung und diesem Stapel gefunden.';
      END IF;
      IF EXISTS(select 1 from stimmzettel1 where id = new.pagination_id and abgebrochen=1 ) then
          signal sqlstate '45000' set message_text = 'Die Paginierung wurde abgebrochen.';
      END IF;


  ELSE
    signal sqlstate '45000' set message_text = 'Der Kistencode ist ungueltig. Er muss mit FC8 oder FC4 beginnen.';
  END IF;
 

END // 


DELIMITER ;


create table if not exists `papervote_optical_data` (
  `pagination_id` bigint not null,
  `data` longtext not null,
  primary key (`pagination_id`),
  constraint `fk_papervote_optical_data_pagination_id` foreign key (`pagination_id`) references `papervote_optical` (`pagination_id`) on delete cascade on update cascade
);

insert ignore into custom_types (
    vendor,
    name,
    id,
    xtype_long_classic,
    extendsxtype_classic,
    xtype_long_modern,
    extendsxtype_modern
  )
values (
    "Tualo",
    "Tualo.PaperVoteOptical.PaginationColumn",
    "Tualo.PaperVoteOptical.PaginationColumn",
    "widget.papervote_paginationcolumn",
    "Ext.grid.column.Column",
    "widget.column",
    "Ext.grid.column.Column"
  ) on duplicate key
update id =
values(id),
  xtype_long_classic =
values(xtype_long_classic),
  extendsxtype_classic =
values(extendsxtype_classic),
  name =
values(name),
  vendor =
values(vendor);


insert ignore into custom_types (
    vendor,
    name,
    id,
    xtype_long_classic,
    extendsxtype_classic,
    xtype_long_modern,
    extendsxtype_modern
  )
values (
    "Tualo",
    "Tualo.PaperVoteOptical.PaginationBPColumn",
    "Tualo.PaperVoteOptical.PaginationBPColumn",
    "widget.papervote_paginationbpcolumn",
    "Ext.grid.column.Column",
    "widget.column",
    "Ext.grid.column.Column"
  ) on duplicate key
update id =
values(id),
  xtype_long_classic =
values(xtype_long_classic),
  extendsxtype_classic =
values(extendsxtype_classic),
  name =
values(name),
  vendor =
values(vendor);


insert ignore into custom_types (
    vendor,
    name,
    id,
    xtype_long_classic,
    extendsxtype_classic,
    xtype_long_modern,
    extendsxtype_modern
  )
values (
    "Tualo",
    "Tualo.PaperVoteOptical.PaginationBPGColumn",
    "Tualo.PaperVoteOptical.PaginationBPGColumn",
    "widget.papervote_paginationbpgcolumn",
    "Ext.grid.column.Column",
    "widget.column",
    "Ext.grid.column.Column"
  ) on duplicate key
update id =
values(id),
  xtype_long_classic =
values(xtype_long_classic),
  extendsxtype_classic =
values(extendsxtype_classic),
  name =
values(name),
  vendor =
values(vendor);