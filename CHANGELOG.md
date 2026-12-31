# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

* Add `esse index reindex` to copy documents between suffixes without resetting an index or moving aliases.

## 0.5.4 - 2026-12-30

* Relicensed from MIT to GPL-3.0-or-later.
* `indices_pointing_to_alias` names the alias as the request index, so `update_aliases` and `reset` work for a user granted only the alias's indices.
* `reset_index` restores `number_of_replicas` and `refresh_interval` without closing and reopening the new index.

## 0.4.1
* Fix `Esse::Index.settings_hash` clobbering nested per-index template values (e.g. `index.number_of_shards`) with flat top-level cluster-level globals (e.g. top-level `number_of_shards`). Both forms are now normalized to the nested form on each side before merging, so the per-index template's explicit value wins as expected.
* Move `INDEX_SIMPLIFIED_SETTINGS` to `Esse::IndexSetting` (kept as a backwards-compatible alias on `Esse::Index::ClassMethods`).

## 0.4.0 - 2024-08-16
* Rename lazy_update_document_attributes to update_lazy_attributes
* Rename eager_include_document_attributes to eager_load_lazy_attributes
* Add preload_lazy_attributes option to the import in order to fetch the lazy attributes in a single query before bulk indexing
* Add `delete_by_query` action to transport and index APIs
* Extends the index to support the `_reindex` api

## 0.3.6 - 2024-08-07
* Esse::LazyDocumentHeader#to_doc return `Esse::DocumentForPartialUpdate` instance to properly separate context metadata from document source
* Add `.collection_class` method to the `Esse::Repository` class to let external plugins and extensions to access it instead of read @collection_proc variable

## 0.3.5 - 2024-08-02
* Add `update_by_query` action to transport and index APIs
* Reset index using `_reindex` api instead of the traditional collection `import` method
* Add --settings option to the CLI
* Lazy document attributes support

## 0.3.2 - 2024-07-12
* fix bulk indexing routing issue
* add `attributes:` to the `Esse::Repository.each_serialized_batch` to preload `lazy_document_attributes`
* Stop stringifying the `lazy_document_attributes` attribute name
* The `Esse::Repository.update_documents_attribute` was not working when calling with a single hash as document

## 0.3.0 - 2024-07-10
* Extend bulk indexing API to support `update`.
* Last attempt of bulk, index each document individually if the bulk fails.
* Include lazy_document_attributes in the index repository
* Tune index settings for better performance during index reset

## 0.2.4 - 2023-11-15
* Add `limit` method to the `Esse::Search::Query` class
* Add `offset` method to the `Esse::Search::Query` class
* Add `limit_value` method to the `Esse::Search::Query` class
* Add `offset_value` method to the `Esse::Search::Query` class
* Expose `cluster` method to the `Esse` module as a shortcut to `Esse.config.cluster`
* Add `deep_dup` method to the `Esse::HashUtils` module
* Move pagination and mutation related methods to a new mixin `Esse::Search::Query::DSL`
