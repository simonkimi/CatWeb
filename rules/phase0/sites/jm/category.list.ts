import { defineList } from 'catweb';
import Album from './album.gallery';
import { listing, categories } from './api';

export default defineList({
  ...listing,
  categoryKey: 'c',
  categories,
  target: Album,
});
