module output
  use constants
  implicit none
contains

  subroutine header_output(filename, names, unit)
    character(len=*), intent(in) :: filename, names(:)
    integer, intent(out) :: unit
    integer :: ios, i
    open (newunit=unit, file=filename, status='replace', action='write', iostat=ios)
    if (ios /= 0) then
      print '(2a)', 'Error: cannot open output file ', trim(filename)
      stop 1
    end if
    write (unit, '(a,*(1x,a))') '# time', (trim(names(i)), i = 1, size(names))
  end subroutine header_output

  subroutine append_output(unit, time, pos)
    integer, intent(in) :: unit
    real(dp), intent(in) :: time, pos(:,:)
    write (unit, '(*(es17.9))') time, pos
  end subroutine append_output

  subroutine print(names, pos, step, time, frames)
    character(len=*), intent(in) :: names(:)
    real(dp), intent(in) :: pos(:,:), time
    integer, intent(in) :: step, frames
    integer :: i

    print '(a,i0,a,i0,a,es12.5,a,i0)', 'objects: ', size(names), '  step: ', step, &
      '  time [days]: ', time, '  frames written: ', frames
    do i = 1, size(names)
      print '(2x,a,3es16.7)', names(i), pos(:,i)
    end do
  end subroutine print
end module output
  