import $ from 'jquery';
import 'select2';

const initSelect2 = () => {
  $('.select2').select2({
    // Allow the dropdown to properly appear over Bootstrap modals
    dropdownParent: $(document.body)
  });
};

export { initSelect2 };
